class_name Crossing
extends Node2D
## Conjuring at the world's crossings (v0.80): a river, a river of lava or a chasm answers as a whole, wherever you
## stand on its bank. What you conjure forms step by step from your side to the other, opens the way for everyone, and
## stays or comes undone (step by step too). Tables in data/cross_data.gd. How it all looks is in world/crossing_art.gd (what
## you cross on) and crossing_fx.gd (what leaves no way across); the river low or out of its bed and the lava grown, in
## crossing_flow.gdshader.
##
## A crossing: {as, p (its middle), n (from your bank to the other), k (how formed, 0..1), until (Save.d.played, or 0),
## going, s (seconds since it began to form, or since a second element changed it), e (since it began to come undone)}. Where one stands, the solids of the water, lava or gap are cut to its shape (_cut).

static var live: Crossing
## Every place to cross in the zone (most have one); live is the one nearest to you.
static var all: Array = []

var site: Dictionary
var pts := PackedVector2Array()
var list: Array = []
## Passing effects: {do, p, n, t, life}.
var fx: Array = []
## Burning spots left on the bank by a conjuring that made the lava worse: {p, t}.
var burning: Array = []
var ford := 0.0
var flood := 0.0
var grow := 0.0
var _solids: Array = []
var _pieces: Array = []
var _body: CollisionObject2D
var _over: Node2D
## Drawn along its real shore: the light while you conjure, and the water or lava when it rises or falls.
var _glow: Node2D
var _level: Node2D
var _mist: Node2D
var _art: CrossingArt
## How much of what a flood or the lava left behind still shows on its banks.
var _stain := 0.0
var _corner := Vector2.ZERO
var _shown := 0.0
var _hot := 0.0

static func T(s: String) -> String: return TranslationServer.translate(s)


## The site's own memory: crossings that stay (or still last), the elements tried, whether it is solved, when it was
## last drunk from.
static func memory(id: String) -> Dictionary:
	if not Save.d.get("cross") is Dictionary: Save.d.cross = {}
	if not Save.d.cross.has(id): Save.d.cross[id] = {"list": [], "tries": [], "solved": false, "drunk": -1e9}
	return Save.d.cross[id]


static func lay(zone: Zone) -> void:
	live = null
	all = []
	if not CrossData.SITES.has(zone.id) or zone.id == PorterData.ZONE and Porter.cold(): return      # (nothing left to cross, v0.138)
	for s in [CrossData.SITES[zone.id]] + CrossData.MORE.get(zone.id, []):
		if s.has("only") and not Seek.laid(s.id): continue
		var c := Crossing.new()
		c.name = "Crossing" + ("" if all.is_empty() else str(all.size()))
		c.site = s
		all.append(c)
		zone.add_child(c)
		c._start(zone)
	live = all[0]


static func by(id: String) -> Crossing:
	for c in all: if is_instance_valid(c) and c.site.id == id: return c
	return null
static func here() -> bool: return live != null and is_instance_valid(live) and Run.zone != null and live.get_parent() == Run.zone


func _start(zone: Zone) -> void:
	for q in site.path: pts.append(Vector2(q[0], q[1]))
	_body = zone.get_node("Lava" if site.kind == "lava" else "Low")
	# the solids of this water, lava or gap: the circles laid along its middle
	for cs in _body.get_children():
		if cs is CollisionShape2D and cs.shape is CircleShape2D and cs.shape.radius < site.w / 2 and cs.shape.radius > site.w * .33 and cs.position.distance_to(nearest(cs.position)) < 4: _solids.append(cs)
	if site.get("cut", false): _solids = _body.get_children().filter(func(cs): return cs is CollisionShape2D and cs.shape is ConvexPolygonShape2D and _beside(cs))
	for m in memory(site.id).list:
		if m.until > 0 and m.until <= Save.d.played: continue
		list.append({"as": m["as"], "p": Vector2(m.p[0], m.p[1]), "n": Vector2(m.n[0], m.n[1]), "k": 1.0, "until": float(m.until), "going": false, "told": false})
	_over = Node2D.new()
	_over.z_index = 3
	_over.draw.connect(_draw_over)
	add_child(_over)
	var tex: Texture2D = load("res://assets/shores/%s.png" % site.get("shore", zone.id))
	var box: Array = site.get("box", [0, 0, zone.size.x, zone.size.y])
	_corner = Vector2(box[0], box[1])
	_glow = _shore(tex, Vector2(box[2], box[3]), preload("res://world/shore_glow.gdshader"))
	_glow.z_index = 3
	_level = _shore(tex, Vector2(box[2], box[3]), preload("res://world/crossing_flow.gdshader"))
	_level.show_behind_parent = true
	_level.material.set_shader_parameter("width", float(site.w))
	_art = CrossingArt.new(self, tex, Vector2(box[2], box[3]))
	add_child(_art)
	_mist = _shore(tex, Vector2(box[2], box[3]), preload("res://world/crossing_mist.gdshader"))
	_mist.z_index = 3
	_cut()


## A layer over the whole map that knows how far every point is from the shore.
func _shore(tex: Texture2D, size: Vector2, shader: Shader) -> Node2D:
	var n := Node2D.new()
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("size", size)
	n.material = m
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	n.draw.connect(func(): n.draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false))
	n.visible = false
	n.position = _corner
	add_child(n)
	return n


## Is this piece of water within reach of its middle line?
func _beside(cs: CollisionShape2D) -> bool:
	var poly: PackedVector2Array = cs.transform * cs.shape.points
	return Geometry2D.offset_polyline(pts, site.w / 2 + 20).any(func(q): return not Geometry2D.intersect_polygons(poly, q).is_empty())


func _length() -> float:
	var l := 0.0
	for i in pts.size() - 1: l += pts[i].distance_to(pts[i + 1])
	return l


## The light along the shore: only while you choose, and not once you chose to conjure right here instead.
func _light(dt: float) -> void:
	var C: Dictionary = Run.conj
	var on: bool = live == self and Conjure.is_open() and not Run.quiet and not Conjure.offering() and not (C.place == "here" and C.places.has("crossing"))
	_shown = move_toward(_shown, 1.0 if on else 0.0, dt * 4)
	_glow.visible = _shown > 0 and not Run.quiet
	if not _glow.visible or Run.P == null: return
	var P := Run.P.position
	_hot = move_toward(_hot, 1.0 if P.distance_to(nearest(P)) <= site.w / 2 + CrossData.REACH else 0.0, dt * 4)
	var gaps := PackedVector4Array([Vector4(site.wood[0] - _corner.x, site.wood[1] - _corner.y, 78, 0)])
	for c in list:
		if gaps.size() < 3 and not c.going: gaps.append(Vector4(c.p.x - _corner.x, c.p.y - _corner.y, reach(), 0))
	while gaps.size() < 3: gaps.append(Vector4.ZERO)
	var m: ShaderMaterial = _glow.material
	m.set_shader_parameter("gaps", gaps)
	m.set_shader_parameter("beside", along(P))
	m.set_shader_parameter("total", _length())
	m.set_shader_parameter("hot", _hot)
	m.set_shader_parameter("shown", _shown)


func _keep() -> void:
	memory(site.id).list = list.filter(func(c): return not c.going).map(func(c): return {"as": c["as"], "p": [c.p.x, c.p.y], "n": [c.n.x, c.n.y], "until": c.until})
	Save.save()


# ---------------------------------------------------------------- the shape of the place

## The nearest point of its middle line.
func nearest(p: Vector2) -> Vector2:
	var best := pts[0]
	for i in pts.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
		if q.distance_squared_to(p) < best.distance_squared_to(p): best = q
	return best


## Its length up to the point of the line nearest to p, and the point (and direction) at a length.
func along(p: Vector2) -> float:
	var best := 1e18
	var out := 0.0
	var run := 0.0
	for i in pts.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
		if q.distance_squared_to(p) < best:
			best = q.distance_squared_to(p)
			out = run + pts[i].distance_to(q)
		run += pts[i].distance_to(pts[i + 1])
	return out


func at_length(d: float) -> Array:
	var run := 0.0
	for i in pts.size() - 1:
		var l := pts[i].distance_to(pts[i + 1])
		if d <= run + l or i == pts.size() - 2:
			return [pts[i].lerp(pts[i + 1], clampf((d - run) / l, 0, 1)), (pts[i + 1] - pts[i]).normalized()]
		run += l
	return [pts[0], Vector2.DOWN]


static func half(c: Dictionary) -> float: return CrossData.LOOKS[c["as"]].get("half", CrossData.HALF)
func reach() -> float: return site.w / 2 + 26

## Is p on a crossing that is formed enough to walk on?
func on(p: Vector2, c: Dictionary, grown := 0.0) -> bool:
	var d: Vector2 = p - c.p
	return absf(d.dot(c.n)) < reach() + grown and absf(d.dot(c.n.orthogonal())) < half(c) + grown


func _quad(c: Dictionary) -> PackedVector2Array:
	var a: Vector2 = c.n * reach()
	var b: Vector2 = c.n.orthogonal() * half(c)
	return PackedVector2Array([c.p - a - b, c.p + a - b, c.p + a + b, c.p - a + b])


static func open_to_walk(c: Dictionary) -> bool: return c.k >= 1.0


## Cut the solids to what stands now: whole where nothing crosses, in pieces beside a crossing, none while it is a ford.
func _cut() -> void:
	for q in _pieces: q.queue_free()
	_pieces = []
	var quads := list.filter(open_to_walk).map(_quad)
	for cs: CollisionShape2D in _solids:
		if cs.shape is ConvexPolygonShape2D:
			var whole: PackedVector2Array = cs.transform * cs.shape.points
			var over := quads.filter(func(q): return not Geometry2D.intersect_polygons(whole, q).is_empty())
			cs.disabled = ford > 0 or not over.is_empty()
			if ford <= 0 and not over.is_empty(): _pieces_of(whole, over)
			continue
		var r: float = cs.shape.radius
		var near := quads.filter(func(q): return Geometry2D.is_point_in_polygon(cs.position, Geometry2D.offset_polygon(q, r)[0]))
		cs.disabled = ford > 0 or not near.is_empty()
		if ford > 0 or near.is_empty(): continue
		var ring := PackedVector2Array()
		for i in 16: ring.append(cs.position + Vector2.from_angle(TAU * i / 16) * r)
		_pieces_of(ring, near)


## What is left of a solid once what crosses it is taken out.
func _pieces_of(ring: PackedVector2Array, near: Array) -> void:
	var left := [ring]
	for q in near:
		var next := []
		for part in left: next.append_array(Geometry2D.clip_polygons(part, q))
		left = next
	for part in left:
		for hull in Geometry2D.decompose_polygon_in_convex(part):
			if hull.size() < 3: continue
			var s := ConvexPolygonShape2D.new()
			s.points = hull
			var n := CollisionShape2D.new()
			n.shape = s
			_body.add_child(n)
			_pieces.append(n)


# ---------------------------------------------------------------- what the rest of the world asks

## Is p over the water by something standing across it, or in it while it can be waded? (world/tide.gd: 2 dry, 1 shallow, 0 neither)
static func dry(zone: Zone, p: Vector2) -> int:
	if not here() or live.get_parent() != zone: return 0
	for c in all:
		if p.distance_to(c.nearest(p)) > c.reach() + 4: continue
		for x in c.list: if open_to_walk(x) and c.on(p, x): return 2
		if c.ford > 0: return 1
	return 0


## How the place slows whoever stands at p (Combat.speed_factor).
static func pace(p: Vector2) -> float:
	if not here(): return 1.0
	for c in all:
		for x in c.list:
			if open_to_walk(x) and c.on(p, x): return CrossData.LOOKS[x["as"]].get("slow", 1.0)
		if c.ford > 0 or c.flood > 0:
			if p.distance_to(c.nearest(p)) < c.site.w / 2 + (CrossData.FLOOD_WIDE if c.flood > 0 else 0.0): return CrossData.WADE
	return 1.0


## The lava beyond its bed, and the fire on its banks (Zone.in_lava).
static func burns(zone: Zone, p: Vector2) -> bool:
	if not here() or live.get_parent() != zone: return false
	if hole(zone, p): return true
	for c in all:
		if c.burning.any(func(b): return b.t > .8 and b.t < CrossData.PATCH_SECS and p.distance_to(b.p) < CrossData.PATCH_R): return true
		if c.grow <= 0 or c.list.any(func(x): return open_to_walk(x) and c.on(p, x)): continue
		if p.distance_to(c.nearest(p)) < c.site.w / 2 + CrossData.GROW_WIDE * c._swell(): return true
	return false


func _swell() -> float: return clampf(minf((CrossData.GROW_SECS - grow) / 3.0, grow / 3.0), 0, 1)


# ---------------------------------------------------------------- conjuring

## Where what you conjure arrives: on your bank, since nearly all of it grows from there to the other; in the middle, what begins there.
static func falls(cr: Dictionary, el: String, from: Vector2) -> Vector2:
	if not cr.does.has("as") and cr.mix.is_empty() and CrossData.MIDDLE[cr.by.site.kind].has(el): return cr.p
	var d: Vector2 = cr.n * cr.by.reach() * .85
	return cr.p - d if from.distance_to(cr.p - d) < from.distance_to(cr.p + d) else cr.p + d


## Lightning with no crossing to change falls from the sky by itself: nothing leaves your hand.
static func from_sky(cr: Dictionary, el: String) -> bool: return el == "lightning" and not cr.does.has("as") and cr.mix.is_empty()


## What answers this element here: {} or {does, p, n, mix (the crossing it changes)}.
static func answers(el: String, verb: String) -> Dictionary:
	if not here(): return {}
	var c := live
	var P := Run.P.position
	var q := c.nearest(P)
	# a crossing already there that takes a second element
	if verb == "create":
		var best := {}
		for x in c.list:
			if x.going or not CrossData.MIX.get(x["as"], {}).has(el): continue
			if P.distance_to(x.p) < c.reach() + CrossData.REACH and (best.is_empty() or P.distance_to(x.p) < P.distance_to(best.p)): best = x
		if not best.is_empty(): return {"does": CrossData.MIX[best["as"]][el], "p": best.p, "n": best.n, "mix": best, "by": c}
	if P.distance_to(q) > c.site.w / 2 + CrossData.REACH: return {}
	var does: Dictionary = CrossData.DOES[c.site.kind][verb].get(el, {})
	if does.is_empty(): return {}
	var out := {"does": does, "p": q, "n": (q - P).normalized() if P.distance_to(q) > 1 else Vector2.RIGHT, "mix": {}, "by": c}
	if does.has("as"): out.merge(c._place(P, CrossData.LOOKS[does["as"]].get("half", CrossData.HALF)), true)
	return out


## Where a crossing goes: straight over from the point nearest to you, or a little up or down where both banks are clear.
func _place(from: Vector2, wide: float) -> Dictionary:
	var d := along(from)
	for i in int(CrossData.LOOK_ALONG / 24) * 2 + 1:
		var off := 24.0 * ceili(i / 2.0) * (1 if i % 2 == 0 else -1)
		var a := at_length(d + off)
		var p: Vector2 = a[0]
		var n: Vector2 = a[1].orthogonal()
		if n.dot(p - from) < 0: n = -n
		if p.distance_to(Vector2(site.wood[0], site.wood[1])) < 150: continue
		if list.any(func(x): return x.p.distance_to(p) < CrossData.APART + wide - CrossData.HALF): continue
		var clear := true
		for side in [-1, 1]:
			# (both banks: ground you can stand on, a little beyond the edge)
			var land: Vector2 = p + n * side * (reach() + 14)
			if not Rect2(Vector2.ONE * 20, get_parent().size - Vector2.ONE * 40).has_point(land) or _blocked(land) or Tide.deep(get_parent(), land): clear = false
		if clear: return {"p": p, "n": n}
	return {"none": true}


func _blocked(p: Vector2) -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = 14
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = Zone.L_WALK | Zone.L_LAVA
	q.collide_with_areas = true
	return not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


## The stream arrived: it takes hold.
static func conjure(el: String, verb: String, a: Dictionary) -> void:
	if not here(): return
	a.get("by", live)._take(el, verb, a)


func _take(el: String, verb: String, a: Dictionary) -> void:
	var does: Dictionary = a.does
	var at: Vector2 = a.p
	if a.has("none"):
		Run.txt(at.x, at.y + 84, T(CrossData.NO_ROOM), "#b9b3dc", true)
		return
	var good: bool = does.fit in TroubleData.GOOD_FITS
	Run.txt(at.x, at.y + 84, T(does.line), MagicData.ELEMENTS[el].c if does.fit != "worse" else "#ff9a7a", true, 3.4)
	var mix: Dictionary = a.mix
	# (it may have come undone while the stream was on its way)
	if not mix.is_empty() and not list.has(mix): return
	var note := "%s:%s:%s" % [site.kind, verb, el] if mix.is_empty() else "mix:%s+%s" % [mix["as"], el]
	var known: bool = Save.d.notes.has(note)
	if not known: Save.d.notes.append(note)
	if does.fit == "worse": _harm(note, known, at)
	var m := memory(site.id)
	if not mix.is_empty():
		if does["as"] == "":
			mix.going = true
			mix.burnt = true
			Sound.play("hit_fire", at)
		else:
			mix["as"] = does["as"]
			mix.until = 0.0
			mix.told = false
			mix.s = 0.0
			if not known: _teach(el, does.fit, CrossData.MIX_SHARE, at)
	else:
		if good and not m.solved:
			# the first time a place is solved: less for every other element tried there before
			_teach(el, does.fit, CrossData.TRIES[mini(m.tries.size(), CrossData.TRIES.size() - 1)], at)
			m.solved = true
		elif not m.solved and not m.tries.has(note): m.tries.append(note)
		if does.has("as"):
			var secs: float = CrossData.LOOKS[does["as"]].secs
			list.append({"as": does["as"], "p": at, "n": a.n, "k": 0.0, "until": Save.d.played + secs if secs > 0 else 0.0, "going": false, "told": false, "s": 0.0})
			# it holds only so many: the oldest comes undone
			var standing := list.filter(func(x): return not x.going)
			if standing.size() > site.most: standing[0].going = true
		else: _do(does.do, at, a.n, el)
	if verb == "absorb" and Save.d.played - m.drunk > CrossData.DRINK_AGAIN:
		m.drunk = Save.d.played
		var got := minf(Run.P.max_mana * CrossData.DRINK, Run.P.max_mana - Run.P.mana)
		Run.P.mana += got
		Run.txt(Run.P.x, Run.P.y - 50, T(CrossData.DRUNK).format({"n": roundi(got)}), "#8fa6ff", true)
	_keep()


func _teach(el: String, fit: String, share: float, at: Vector2) -> void:
	var n := roundi(TroubleData.BASE.mastery * (1 + TroubleData.FIT_BONUS[fit]) * share)
	Rules.gain(el, n)
	Run.txt(at.x, at.y + 110, T("+{n} {el} mastery").format({"n": n, "el": T(MagicData.ELEMENTS[el].name)}), "#ffd76a", true, 3.4)


## Made worse: the first time teaches (and warns); once your notes say what it does, it is a choice, and it counts.
func _harm(note: String, known: bool, at: Vector2) -> void:
	if not known:
		if not Save.d.warned.has(note): Save.d.warned.append(note)
		Run.txt(at.x, at.y + 110, T(TroubleData.WARN_ANY), "#c07060", true, Troubles.WARN_TIME)
	else:
		Karma.shift(-CrossData.HARM)
		Karma.word(Run.zone.id, "bad", CrossData.HARM * KarmaData.WORD_PER_KARMA)


## What an element does without leaving a crossing.
func _do(what: String, at: Vector2, n: Vector2, el := "") -> void:
	fx.append({"do": what, "el": el, "p": at, "n": n, "t": 0.0, "life": {"fog": 9.0, "foam": 4.0, "steam": 3.5, "zap": 1.9, "sparks": 1.9, "melt": 3.0, "fall": 2.0, "spit": 2.6, "climb": 4.0}.get(what, .1)})
	match what:
		"ford":
			flood = 0.0
			ford = CrossData.FORD_SECS
			_cut()
		"flood":
			if ford > 0: _end_ford()
			flood = CrossData.FLOOD_SECS
			# the current takes the sandbars
			for x in list:
				if x["as"] == "sandbar": x.going = true
		"grow": grow = CrossData.GROW_SECS
		"spit":
			for i in 9:
				var to: Vector2 = at - n * (site.w / 2 + randf_range(10, 130)) + n.orthogonal() * randf_range(-170, 170)
				burning.append({"p": to, "t": -randf_range(.7, 1.9), "from": at + at.direction_to(to) * 22, "fly": .6})
		"climb":
			for i in 8: burning.append({"p": at - n * (site.w / 2 + 6 + i * 20) + n.orthogonal() * 34 * sin(i * 1.4), "t": -.7 - i * .15})
		"zap":
			Sound.play("thunder", at)
			var all: Array = Run.E.filter(func(e): return e.trouble == "")
			for e in all:
				if e.position.distance_to(nearest(e.position)) < site.w / 2: Combat.stun_e(e, 1.5)
			if Run.P.position.distance_to(nearest(Run.P.position)) < site.w / 2: Run.P.stun = maxf(Run.P.stun, .8)


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not here(): return
	var P := Run.P.position
	for c in all:
		c._tick(dt)
		if c != live and P.distance_to(c.nearest(P)) - c.site.w / 2 < P.distance_to(live.nearest(P)) - live.site.w / 2: live = c


func _tick(dt: float) -> void:
	var changed := false
	for c in list:
		var L: Dictionary = CrossData.LOOKS[c["as"]]
		if c.until > 0 and not c.going:
			var left: float = c.until - Save.d.played
			if left < CrossData.FRAY and not c.told:
				c.told = true
				if Run.P.position.distance_to(c.p) < 600: Run.txt(c.p.x, c.p.y - 60, T(L.gone), "#ffcf8a", true, 2.5)
			if left <= 0:
				c.going = true
				_keep()
		var was: bool = open_to_walk(c)
		c.s = c.get("s", 99.0) + dt
		if c.going: c.e = c.get("e", 0.0) + dt
		if c["as"] == "icecrust" and was: _tread(c, dt)
		c.k = clampf(c.k + dt / (-(CrossData.BURN if c.get("burnt", false) else L.get("undo", CrossData.UNDO)) if c.going else L.form), 0, 1)
		if was != open_to_walk(c):
			changed = true
			if was: _drop(c)
	var n := list.size()
	list = list.filter(func(c): return not (c.going and c.k <= 0))
	if n != list.size(): changed = true
	if ford > 0:
		ford -= dt
		if ford <= 0: _end_ford()
	flood = maxf(0, flood - dt)
	grow = maxf(0, grow - dt)
	if changed: _cut()
	for f in fx: f.t += dt
	fx = fx.filter(func(f): return f.t < f.life)
	for b in burning: b.t += dt
	burning = burning.filter(func(b): return b.t < CrossData.PATCH_SECS + 1.6)      # (it no longer burns, but its mark is still there)


## What you stood on is gone: the river carries you to the nearest bank, soaked; a chasm hurts; lava needs no help.
func _drop(c: Dictionary) -> void:
	if c["as"] == "icecrust":
		for b: Body in [Run.P] + Run.E: if c.get("from", {}).has(b.get_instance_id()) and absf((b.position - c.p).dot(c.n)) < site.w / 2 and _heavy(b): _sunk(b, c)
	if site.kind == "lava": return
	for b: Body in [Run.P] + Run.E:
		if absf((b.position - c.p).dot(c.n)) < site.w / 2 + b.r and on(b.position, c): _wash(b)


## The crust of ice over lava: each piece cracks under whoever steps on it and breaks a moment later. c.trod: {piece: seconds since};
## c.from: {who: the bank they came on by, -1 or 1}.
func _tread(c: Dictionary, dt: float) -> void:
	var trod: Dictionary = c.get_or_add("trod", {})
	var from: Dictionary = c.get_or_add("from", {})
	for i in trod: trod[i] += dt
	for b: Body in [Run.P] + Run.E:
		var id := b.get_instance_id()
		if b.hp <= 0 or not on(b.position, c):
			from.erase(id)
			continue
		var x: float = (b.position - c.p).dot(c.n)
		if not from.has(id): from[id] = -1.0 if x < 0 else 1.0
		if absf(x) >= site.w / 2 or not _heavy(b): continue
		for o: Vector2 in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var i := _art.floe_at(c, b.position + o * b.r * .6)
			if i >= 0 and not trod.has(i):
				trod[i] = 0.0
				if randf() < .35: Sound.play("hit_frost", b.position, -12, 1.5)
		if broken(c, _art.floe_at(c, b.position)): _sunk(b, c)


## Does it weigh on the crust? Not what flies, nor what is at home in the lava; nor you, in the middle of a dash.
func _heavy(b: Body) -> bool:
	if b is Enemy: return b.trouble == "" and not Spire.flyer(b) and b.tier != "boss" and not b.def.attacks.any(func(a): return a.el == "fire")
	return Run.P.iframes <= 0


## When a piece breaks, in seconds since it was stepped on.
static func cracks(i: int) -> float: return lerpf(CrossData.CRACKS[0], CrossData.CRACKS[1], CrossingArt.rnd(i * 3.7))
static func broken(c: Dictionary, i: int) -> bool: return c.has("trod") and c.trod.get(i, 0.0) > cracks(i)


## Is there a hole in a crust of ice at p? (Creatures go round it, and it burns: Zone.bad_step, burns.)
static func hole(zone: Zone, p: Vector2) -> bool:
	if not here() or live.get_parent() != zone: return false
	for c in all:
		if c.site.kind != "lava": continue
		for x in c.list: if x.get("trod", {}) and open_to_walk(x) and absf((p - x.p).dot(x.n)) < c.site.w / 2 and c.on(p, x) and broken(x, c._art.floe_at(x, p)): return true
	return false


## Into the lava: out again on the bank you set off from.
func _sunk(b: Body, c: Dictionary) -> void:
	var side: float = c.from.get(b.get_instance_id(), -1.0)
	c.get_or_add("fell", []).append({"p": b.position, "s": Run.time})
	Sound.play("hit_fire", b.position, 0, .7)
	b.position = c.p + c.n * side * (reach() + maxf(14, b.r))
	b.kx = 0.0
	b.ky = 0.0
	b.lava_t = .5
	c.from.erase(b.get_instance_id())
	Combat.deal(b, b.max * CrossData.FALL, Color("#ff8a4a"), false)
	Run.ring(b.x, b.y, 44, "#ff7a2a", .5)
	if b == Run.P:
		Run.shake = maxf(Run.shake, 6.0)
		Run.txt(b.x, b.y - 34, "Lava!", "#ff7a2a", true)


func _wash(b: Body) -> void:
	var q := nearest(b.position)
	var a := at_length(along(b.position))
	var side: Vector2 = a[1].orthogonal()
	if side.dot(b.position - q) < 0: side = -side
	b.position = q + side * (site.w / 2 + b.r + 6)
	if (_blocked(b.position) or Tide.deep(get_parent(), b.position)) and not _blocked(q - side * (site.w / 2 + b.r + 6)): b.position = q - side * (site.w / 2 + b.r + 6)
	if site.kind == "river":
		b.st.water = maxf(b.st.water, 3.0)
		Run.ring(b.x, b.y, 40, "#8cc4e6", .5)
	else: Combat.deal(b, b.max * CrossData.FALL, Color("#ff8080"), false)


func _end_ford() -> void:
	ford = 0.0
	_cut()
	for b: Body in [Run.P] + Run.E:
		if b.position.distance_to(nearest(b.position)) < site.w / 2 and not list.any(func(x): return open_to_walk(x) and on(b.position, x)): _wash(b)


# ---------------------------------------------------------------- drawing

func _process(dt: float) -> void:
	_light(dt)
	_flow(dt)
	_art.refresh()
	queue_redraw()
	_over.queue_redraw()


## How far the river has got out of its bed, and how far it has sunk into it.
func swollen() -> float: return clampf(minf((CrossData.FLOOD_SECS - flood) / 2.4, flood / 2.0), 0, 1)
func sunk() -> float: return clampf(minf((CrossData.FORD_SECS - ford) / 1.9, ford / 2.0), 0, 1)


## The river low or out, or the lava grown; and the steam that lies along them.
func _flow(dt: float) -> void:
	var k := sunk() if ford > 0 else swollen() if flood > 0 else _swell() if grow > 0 else 0.0
	_stain = maxf(k, move_toward(_stain, 0, dt / 1.5)) if flood > 0 or grow > 0 else move_toward(_stain, 0, dt / 1.5)
	_level.visible = k > 0 or _stain > 0
	if _level.visible:
		var m: ShaderMaterial = _level.material
		m.set_shader_parameter("what", 0 if ford > 0 else 2 if site.kind == "lava" else 1)
		m.set_shader_parameter("k", k)
		m.set_shader_parameter("burnt", _stain)
		m.set_shader_parameter("wide", CrossData.GROW_WIDE if site.kind == "lava" else CrossData.FLOOD_WIDE)
		m.set_shader_parameter("way", _way(Run.P.position))
		m.set_shader_parameter("corner", _corner)
		CrossingArt.tide(m)
	var fog: Array = fx.filter(func(f): return f.do == "fog") if site.kind != "chasm" else []
	_mist.visible = not fog.is_empty()
	if fog.is_empty(): return
	var m: ShaderMaterial = _mist.material
	var f: Dictionary = fog[-1]
	m.set_shader_parameter("from", f.p - _corner)
	m.set_shader_parameter("way", _way(f.p))
	m.set_shader_parameter("grown", 1 - pow(1 - minf(1, f.t / 2.1), 3))
	m.set_shader_parameter("gone", clampf((f.t - f.life + 2.5) / 2.4, 0, 1))
	if site.kind == "lava":
		m.set_shader_parameter("thick", 1.8)
		m.set_shader_parameter("pale", Color("#fffaf7"))
		m.set_shader_parameter("dark", Color("#baaaa6"))


## Which way it runs beside p.
func _way(p: Vector2) -> Vector2:
	var d: Vector2 = at_length(along(p))[1]
	return -d if d.y < 0 else d


## The stretch of the middle line near you (the rest is off screen).
func stretch(d := 1150.0) -> PackedVector2Array:
	var l := along(Run.P.position)
	var out := PackedVector2Array()
	var s := maxf(0, l - d)
	while s < l + d:
		out.append(at_length(s)[0])
		s += 24
	return out


## The mine's own gangway, dragged over by its chain, and not one you conjured.
func mines(c: Dictionary) -> bool: return c["as"] == "steel" and site.id == "deepgap" and c.p.distance_to(Deep.at(DeepData.GANGWAY)) < 4


## The two walkways that are not conjured; the rest is CrossingArt's.
func _draw() -> void:
	if Run.P == null: return
	if ford > 0: _bed()
	var L := reach()
	for c in list:
		var k: float = c.k
		if c["as"] == "gangway":
			# (an old iron one of the Forge's, pushed over by hand, v0.134)
			draw_set_transform(c.p, c.n.angle())
			Herd.plank(self, Rect2(-L - 14, -CrossData.HALF * .72, L * 2 + 28, CrossData.HALF * 1.44), minf(1, k * 3))
		elif mines(c):
			draw_set_transform(c.p, c.n.angle())
			var t := MineArt.tex("gangway")
			var s := Vector2(L * 2 / (3.5 * MineArt.PX), MineArt.K)
			draw_texture_rect(t, Rect2(-t.get_size() * s / 2 + Vector2(-L * 1.4 * (1 - k), 0), t.get_size() * s), false, Color(1, 1, 1, minf(1, k * 2)))
	draw_set_transform(Vector2.ZERO)


## What the river leaves on its bed: pools, weeds laid down by the water that went, stones and a fish.
func _bed() -> void:
	var k := clampf((sunk() - .45) / .4, 0, 1)
	if k <= 0: return
	var t := CrossingArt.pic("river")
	var L := stretch(900)
	for i in range(1, L.size() - 1, 2):
		var n := L[i].x * .37 + L[i].y
		var o := (L[i + 1] - L[i - 1]).normalized()
		var side := 1 if CrossingArt.rnd(n) < .5 else -1
		var p: Vector2 = L[i] + o.orthogonal() * side * site.w * (.27 + .13 * CrossingArt.rnd(n * 3))
		draw_set_transform(p, o.angle() - PI / 2, Vector2.ONE * .375 * (.8 + .5 * CrossingArt.rnd(n * 7)))
		match int(CrossingArt.rnd(n * 5) * 5):
			0: draw_texture_rect_region(t, Rect2(-54, -60, 107, 120), Rect2(107 * (i % 5), 0, 107, 120), Color(1, 1, 1, k))
			1, 2: draw_texture_rect_region(t, Rect2(-34, -72, 68, 145), Rect2(535 + 68 * (i % 4), 0, 68, 145), Color(1, 1, 1, k))
	draw_set_transform(Vector2.ZERO)


## Over the people: what flies, and the glow of a place that can answer while the book is raised.
func _draw_over() -> void:
	if Run.P == null: return
	CrossingFX.over(_over, self)
	if not Conjure.is_open() or Run.quiet or Conjure.offering(): return
	# (the light along the shore is _light's)
	if Run.conj.place == "here" and Run.conj.places.has("crossing"): return
	var P := Run.P.position
	var pulse := .75 + .25 * sin(Run.time * 3)
	# a crossing that would take a second conjuring: a circle not quite closed
	for c in list:
		if c.going or c.k < 1 or not CrossData.MIX.has(c["as"]): continue
		var near := .85 if P.distance_to(c.p) < reach() + CrossData.REACH else .2
		_over.draw_arc(c.p, 34, Run.time * .5, Run.time * .5 + TAU * .72, 40, Color("#fff6d8", near * pulse), 3, true)
		_over.draw_arc(c.p, 27, -Run.time * .5, -Run.time * .5 + TAU * .72, 40, Color("#ffe9a8", near * pulse * .7), 1.6, true)

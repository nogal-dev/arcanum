class_name Crossing
extends Node2D
## Conjuring at the world's crossings (v0.80): a river, a river of lava or a chasm answers as a whole, wherever you
## stand on its bank. What you conjure forms step by step from your side to the other, opens the way for everyone, and
## stays or comes undone (step by step too). Tables in data/cross_data.gd. The drawings are stand-ins, in code, until the
## Cartographer's strips arrive.
##
## A crossing: {as, p (its middle), n (from your bank to the other), k (how formed, 0..1), until (Save.d.played, or 0),
## going}. Where one stands, the solids of the water, lava or gap are cut to its shape (_cut).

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
	_level = _shore(tex, Vector2(box[2], box[3]), preload("res://world/shore_band.gdshader"))
	_level.show_behind_parent = true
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


## The layers of water or lava, each [colour, how far out from the shore].
func _bands(layers: Array) -> void:
	var cols := PackedColorArray()
	var outs := PackedFloat32Array()
	for i in 3:
		cols.append(layers[i][0] if i < layers.size() else Color(0, 0, 0, 0))
		outs.append(layers[i][1] if i < layers.size() else 0.0)
	_level.material.set_shader_parameter("cols", cols)
	_level.material.set_shader_parameter("outs", outs)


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
	for c in all:
		if c.burning.any(func(b): return b.t > .8 and p.distance_to(b.p) < CrossData.PATCH_R): return true
		if c.grow <= 0 or c.list.any(func(x): return open_to_walk(x) and c.on(p, x)): continue
		if p.distance_to(c.nearest(p)) < c.site.w / 2 + CrossData.GROW_WIDE * c._swell(): return true
	return false


func _swell() -> float: return clampf(minf((CrossData.GROW_SECS - grow) / 3.0, grow / 3.0), 0, 1)


# ---------------------------------------------------------------- conjuring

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
			_spots(mix.p, 5, 60)
			Sound.play("hit_fire", at)
		else:
			mix["as"] = does["as"]
			mix.until = 0.0
			mix.told = false
			mix.set_from = Run.time
			if not known: _teach(el, does.fit, CrossData.MIX_SHARE, at)
	else:
		if good and not m.solved:
			# the first time a place is solved: less for every other element tried there before
			_teach(el, does.fit, CrossData.TRIES[mini(m.tries.size(), CrossData.TRIES.size() - 1)], at)
			m.solved = true
		elif not m.solved and not m.tries.has(note): m.tries.append(note)
		if does.has("as"):
			var secs: float = CrossData.LOOKS[does["as"]].secs
			list.append({"as": does["as"], "p": at, "n": a.n, "k": 0.0, "until": Save.d.played + secs if secs > 0 else 0.0, "going": false, "told": false})
			# it holds only so many: the oldest comes undone
			var standing := list.filter(func(x): return not x.going)
			if standing.size() > site.most: standing[0].going = true
		else: _do(does.do, at, a.n)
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


func _spots(at: Vector2, n: int, spread: float) -> void:
	for i in n: burning.append({"p": at + Vector2.from_angle(randf() * TAU) * randf() * spread, "t": -i * .12})


## What an element does without leaving a crossing.
func _do(what: String, at: Vector2, n: Vector2) -> void:
	fx.append({"do": what, "p": at, "n": n, "t": 0.0, "life": {"fog": 9.0, "foam": 4.0, "steam": 3.5, "zap": .9, "sparks": 1.6, "melt": 3.0, "fall": 1.8}.get(what, 1.0)})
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
			for i in 9: burning.append({"p": at - n * (site.w / 2 + randf_range(10, 130)) + n.orthogonal() * randf_range(-170, 170), "t": -randf() * 1.2})
		"climb":
			for i in 8: burning.append({"p": at - n * (site.w / 2 + 6 + i * 20) + n.orthogonal() * 34 * sin(i * 1.4), "t": -i * .15})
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
		c.k = clampf(c.k + dt / (-CrossData.UNDO if c.going else L.form), 0, 1)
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
	burning = burning.filter(func(b): return b.t < CrossData.PATCH_SECS)


## What you stood on is gone: the river carries you to the nearest bank, soaked; a chasm hurts; lava needs no help.
func _drop(c: Dictionary) -> void:
	if site.kind == "lava": return
	for b: Body in [Run.P] + Run.E:
		if absf((b.position - c.p).dot(c.n)) < site.w / 2 + b.r and on(b.position, c): _wash(b)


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


# ---------------------------------------------------------------- drawing (stand-ins)

const STONE := Color("#8b8a86")
const INK := Color("#26221f")

func _process(dt: float) -> void:
	_light(dt)
	_level.visible = flood > 0 or ford > 0 or grow > 0
	queue_redraw()
	_over.queue_redraw()


## The stretch of the middle line near you (the rest is off screen).
func _stretch(d := 1150.0) -> PackedVector2Array:
	var l := along(Run.P.position)
	var out := PackedVector2Array()
	var s := maxf(0, l - d)
	while s < l + d:
		out.append(at_length(s)[0])
		s += 24
	return out


func _draw() -> void:
	if Run.P == null: return
	var W: float = site.w
	if flood > 0:
		var k := clampf(minf((CrossData.FLOOD_SECS - flood) / 2.5, flood / 4.0), 0, 1)
		var s := _stretch()
		_bands([[Color("#4a7480", .42 * k), CrossData.FLOOD_WIDE * k], [Color("#5f97a8", .3 * k), CrossData.FLOOD_WIDE * .6 * k]])
		for i in range(2, s.size() - 2, 3):
			var h := Effects.hh(s[i].x)
			var o := (s[i + 1] - s[i - 1]).normalized()
			var e := s[i] + o.orthogonal() * (h - .5) * (W + CrossData.FLOOD_WIDE * 1.6 * k) + o * fmod(Run.time * 26 + h * 90, 90)
			draw_line(e, e + o * (18 + 20 * h), Color("#d6eef4", .35 * k), 2.2, true)
	if ford > 0:
		var k := clampf(minf((CrossData.FORD_SECS - ford) / 2.0, ford / 3.0), 0, 1)
		var s := _stretch()
		_bands([[Color("#453d2e", .96 * k), 0.0], [Color("#6a5f45", .95 * k), W * -.1], [Color("#5c98a8", .5 * k), W * -.36]])
		for i in range(1, s.size() - 1, 1):
			var o := (s[i + 1] - s[i]).normalized().orthogonal()
			var h := Effects.hh(s[i].x * .37 + s[i].y)
			_rock(s[i] + o * (h - .5) * W * .72, 5 + 9 * Effects.hh(h * 91), h * 9, STONE.darkened(.25), k)
	if grow > 0:
		var k := _swell()
		var s := _stretch()
		var wide := W + CrossData.GROW_WIDE * 2 * k
		_bands([[Color("#3a1710", .9 * k), CrossData.GROW_WIDE * k + 9], [Color("#c2461a", k), CrossData.GROW_WIDE * k]])
		# (crust and bright patches over it, drifting, so it reads as the same lava)
		for i in range(1, s.size() - 1):
			var o := (s[i + 1] - s[i - 1]).normalized()
			for q in 7:
				var h := Effects.hh(s[i].x * .7 + q * 17.3)
				var e := s[i] + o.orthogonal() * ((q + h) / 7.0 - .5) * wide * .92 + o * (h * 24 + 5 * sin(Run.time * .8 + h * 20))
				_rock_soft(e, 7 + 11 * h, h * 9, Color("#7a2410", .75 * k) if q % 3 else Color("#ff9a34", .8 * k))
	for b in burning:
		if b.t < 0: continue
		var k := clampf(minf(b.t / .8, (CrossData.PATCH_SECS - b.t) / 2.0), 0, 1)
		draw_circle(b.p, CrossData.PATCH_R * (.4 + .6 * k), Color("#3a1a10", .7 * k))
		for q in 5:
			var a: float = q * TAU / 5 + b.p.x
			var up := 8 + 9 * absf(sin(Run.time * 7 + q * 2 + b.p.y))
			var o: Vector2 = b.p + Vector2.from_angle(a) * CrossData.PATCH_R * .5 * k
			draw_colored_polygon(PackedVector2Array([o + Vector2(-7, 4), o + Vector2(7, 4), o + Vector2(0, -up * k - 3)]), Color("#ff8a2a" if q % 2 else "#ffc24a", .9 * k))
	for c in list: _draw_crossing(c)
	draw_set_transform(Vector2.ZERO)


## In a crossing's own axes: x from your bank (-L) to the other (L), y across it (-H to H). k: how formed.
var _drawn := {}

func _draw_crossing(c: Dictionary) -> void:
	_drawn = c
	var L := reach()
	var H := half(c)
	draw_set_transform(c.p, c.n.angle())
	var k: float = c.k
	# about to go, it frays
	var fray := clampf(1 - (c.until - Save.d.played) / CrossData.FRAY, 0, 1) if c.until > 0 else 0.0
	var sd: float = c.p.x * .13 + c.p.y * .07
	match c["as"]:
		"stone": _stones(L, H, k, sd, STONE)
		"steel": _steel(L, H, k)
		"gangway": _gangway(L, H, k)
		"roots": _braid(L, H, k, sd, Color("#6d4a2c"), 6, 10.0)
		"vines": _vines(L, H, k)
		"ice", "icecrust": _ice(L, H, k, sd, fray)
		"reinforced":
			_ice(L, H, 1.0 if not c.going else k, sd, 0)
			_stones(L, H * .8, k if c.going else minf(1, (Run.time - c.get("set_from", -9.0)) / 1.4), sd, STONE, .55)
		"sandbar": _patch(L, H, k * (1 - .35 * fray), sd, Color("#c9ad74"), Color("#a88c58"))
		"glassbar", "glass":
			_patch(L, H, k, sd, Color("#7fb8a4", .82), Color("#d8f4e6", .9))
			_cracks(L, H, k, sd, Color("#e8fff4", .75))
			for i in 4: draw_line(Vector2(lerpf(-L, L, (i + .3) / 4), -H * .5), Vector2(lerpf(-L, L, (i + .5) / 4), H * .1), Color(1, 1, 1, .4 * k), 3, true)
		"obsidian":
			_patch(L, H, k, sd, Color("#17131c"), Color("#4a3d5c"))
			for i in 9:
				if (i + .5) / 9 < k:
					var o := Vector2(lerpf(-L, L, (i + .5) / 9), (Effects.hh(sd + i * 3) - .5) * H * 1.3)
					draw_colored_polygon(PackedVector2Array([o + Vector2(-13, 3), o + Vector2(0, -8), o + Vector2(12, -2), o + Vector2(2, 6)]), Color("#3b3148"))
					draw_line(o + Vector2(-11, 1), o + Vector2(0, -7), Color("#9a8cc0", .8), 1.5, true)
		"cooled":
			_patch(L, H, k, sd, Color("#2c2624"), Color("#4a403b"))
			_cracks(L, H, k, sd, Color("#c8501c", .25 + .15 * sin(Run.time * 1.7)))
			_cracks(L, H, k, sd + 7, Color("#15110f", .8))
		"slabs", "settled":
			for i in 5:
				var a := (i + .5) / 5
				var f := clampf(k * 6 - i, 0, 1)
				# they go under one by one, from your side
				if c["as"] == "slabs": f *= 1 - clampf(fray * 5.5 - i, 0, 1) * .8
				for q in 2:
					var o := Vector2(lerpf(-L, L, a), (q - .5) * H * .95) + Vector2(0, 2 * sin(Run.time * 1.3 + i + q * 2) if c["as"] == "slabs" else 0.0)
					_slab(o, L / 5 * .92, H * .44, f, sd + i * 5 + q, c["as"] == "settled")
		"scar":
			_patch(L, H * 1.05, k, sd, Color("#6b4a2e"), Color("#7d5a3a"))
			var line := PackedVector2Array()
			for i in 13: line.append(Vector2((Effects.hh(sd + i) - .5) * 16, lerpf(-H, H, i / 12.0)))
			draw_polyline(line, Color("#2e1d12", .9 * k), 7 - 3 * k, true)
			for i in 10: _rock(Vector2((Effects.hh(sd + i * 2) - .5) * 44, (Effects.hh(sd + i * 5) - .5) * H * 1.8), 3 + 4 * Effects.hh(sd + i), i, Color("#8a6a4a"), k)
		"updraft":
			draw_rect(Rect2(-L * .8, -H, L * 1.6, H * 2), Color("#cfeee2", .16 * k * (1 - .6 * fray)))
			for i in 26:
				var h := Effects.hh(sd + i * 3)
				var u := fmod(Run.time * (.5 + h * .5) + h * 7, 1.0)
				var o := Vector2(lerpf(-L, L, Effects.hh(sd + i)), (h - .5) * H * 1.8)
				draw_arc(o, 8 + 22 * u, u * 5 + h * 6, u * 5 + h * 6 + 2.2, 12, Color("#e8fff4", .95 * k * (1 - u) * (1 - .6 * fray)), 3, true)


func _rock_soft(p: Vector2, r: float, a: float, c: Color) -> void:
	var q := PackedVector2Array()
	for i in 7: q.append(p + Vector2.from_angle(a + TAU * i / 7) * r * (.75 + .35 * Effects.hh(a * 3 + i)))
	draw_colored_polygon(q, c)


func _rock(p: Vector2, r: float, a: float, c: Color, k: float) -> void:
	if k * r < 1: return
	var q := PackedVector2Array()
	for i in 7: q.append(p + Vector2.from_angle(a + TAU * i / 7) * r * k * (.8 + .3 * Effects.hh(a * 3 + i)))
	draw_colored_polygon(q, c)
	q.append(q[0])
	draw_polyline(q, INK, 1.6, true)


func _stones(L: float, H: float, k: float, sd: float, col: Color, size := 1.0) -> void:
	var cols := int(L * 2 / 27)
	draw_rect(Rect2(-L, -H * .85, L * 2 * k, H * 1.7), Color(0, 0, 0, .28 * size))
	for i in cols:
		for j in 4:
			var h := Effects.hh(sd + i * 7 + j * 13)
			# each comes up a little before the next, with a small overshoot
			var f := clampf(k * (cols + 3) - i - h * 2, 0, 1)
			f = f * (1 + .25 * sin(f * PI))
			_rock(Vector2(-L + (i + .5) * L * 2 / cols + (h - .5) * 8, (j - 1.5) * H * .5 + (Effects.hh(h * 77) - .5) * 9), (16 + 4 * h) * size, h * 9, col.lerp(Color("#6f6a62"), Effects.hh(h * 31)).lightened(.08 * h), f)


## An old iron walkway of the Forge's, pushed over by hand (v0.134).
func _gangway(L: float, H: float, k: float) -> void: Herd.plank(self, Rect2(-L - 14, -H * .72, L * 2 + 28, H * 1.44), minf(1, k * 3))


func _steel(L: float, H: float, k: float) -> void:
	# (the mine's own gangway, dragged over by its chain)
	if site.id == "deepgap" and _drawn.p.distance_to(Deep.at(DeepData.GANGWAY)) < 4:
		var t := MineArt.tex("gangway")
		var s := Vector2(L * 2 / (3.5 * MineArt.PX), MineArt.K)
		draw_texture_rect(t, Rect2(-t.get_size() * s / 2 + Vector2(-L * 1.4 * (1 - k), 0), t.get_size() * s), false, Color(1, 1, 1, minf(1, k * 2)))
		return
	var n := maxi(3, int(L * 2 / 30))
	for i in n:
		var f := clampf(k * (n + 1) - i, 0, 1)
		if f <= 0: continue
		var x0 := -L + i * L * 2 / n
		var w := L * 2 / n - 2
		draw_rect(Rect2(x0, -H * .9 * f, w, H * 1.8 * f), Color("#5d666f") if i % 2 else Color("#68727c"))
		draw_rect(Rect2(x0, -H * .9 * f, w, H * 1.8 * f), Color("#23272c"), false, 1.6)
		for s in [-1.0, 1.0]:
			draw_rect(Rect2(x0 - 1, s * H * .88 * f - 4, w + 2, 8), Color("#3a4148"))
			draw_circle(Vector2(x0 + w / 2, s * H * .88 * f), 2, Color("#b8c2cc"))
		if f < 1: draw_line(Vector2(x0 + w / 2, -H), Vector2(x0 + w / 2, H), Color("#dff0ff", 1 - f), 4, true)


## Strands from both banks that meet and braid in the middle.
func _braid(L: float, H: float, k: float, sd: float, col: Color, n: int, w: float) -> void:
	for pass_n in 2:
		for i in n:
			for s in [-1.0, 1.0]:
				var q := PackedVector2Array()
				var far := L * (1 - 1.06 * k)
				var x := L + 12
				while x > far:
					var u := x / L
					q.append(Vector2(s * x, (i - (n - 1) / 2.0) / n * H * 1.75 + sin(u * 5 * s + i * 2.1 + sd) * 11 * (1.1 - absf(u) * .5)))
					x -= 9
				if q.size() < 2: continue
				draw_polyline(q, INK if pass_n == 0 else col.lerp(Color("#8a6238"), Effects.hh(i + sd)), w + (4 if pass_n == 0 else 0), true)
				if pass_n == 1 and k >= 1 and i % 2 == 0:
					for z in 2: draw_circle(q[(4 + z * 5 + i) % q.size()] + Vector2(0, 6), 4, Color("#5f8a3a"))


func _vines(L: float, H: float, k: float) -> void:
	var n := int(L * 2 / 13)
	for i in n:
		if absf((i + .5) / n - .5) * 2 < 1 - k: continue
		var x := -L + (i + .5) * L * 2 / n
		draw_line(Vector2(x, -H * .72), Vector2(x + 3 * sin(i * 2.0), H * .72), INK, 9)
		draw_line(Vector2(x, -H * .72), Vector2(x + 3 * sin(i * 2.0), H * .72), Color("#5a6b34") if i % 2 else Color("#6d7d3e"), 6)
	for s in [-1.0, 1.0]:
		for side in [-1.0, 1.0]:
			var q := PackedVector2Array()
			for i in 13: q.append(Vector2(s * lerpf(L + 10, L * (1 - k), i / 12.0), side * H * .74 + 4 * sin(i * 1.1 + side)))
			draw_polyline(q, INK, 10, true)
			draw_polyline(q, Color("#4d7a34"), 6.5, true)


func _ice(L: float, H: float, k: float, sd: float, fray: float) -> void:
	var n := maxi(4, int(L * 2 / 32))
	for i in n:
		var f := clampf(k * (n + 1) - i, 0, 1)
		if f <= 0: continue
		var gap := 6 * fray
		var x0 := -L + i * L * 2 / n + gap
		var x1 := -L + (i + 1) * L * 2 / n - gap
		var a := H * (.82 + .2 * Effects.hh(sd + i)) * f * (1 - .3 * fray)
		var b := H * (.82 + .2 * Effects.hh(sd + i + 1)) * f * (1 - .3 * fray)
		var q := PackedVector2Array([Vector2(x0, -a), Vector2(x1, -b), Vector2(x1, b), Vector2(x0, a)])
		draw_colored_polygon(q, Color("#bfe6f5", .92 - .25 * fray))
		draw_line(q[0], q[1], Color("#f4fdff"), 3, true)
		draw_line(q[3], q[2], Color("#7fb6cf"), 3, true)
		draw_line(Vector2(x0 + 6, -a * .5), Vector2(x1 - 4, -b * .1), Color(1, 1, 1, .55), 2, true)
	_cracks(L, H * .8, k, sd, Color("#5f9ab8", .35 + .6 * fray))


func _cracks(L: float, H: float, k: float, sd: float, col: Color) -> void:
	for i in 5:
		var x := lerpf(-L, L, (i + .5) / 5)
		if (i + .5) / 5 > k: break
		var q := PackedVector2Array()
		for j in 6: q.append(Vector2(x + (Effects.hh(sd + i * 9 + j) - .5) * 30, lerpf(-H, H, j / 5.0) * .85))
		draw_polyline(q, col, 2, true)


## One rough-edged piece of ground that grows from your bank to the other.
func _patch(L: float, H: float, k: float, sd: float, col: Color, edge: Color) -> void:
	if k <= .03: return
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	var end := lerpf(-L, L, k)
	for i in 15:
		var x := lerpf(-L, end, i / 14.0)
		up.append(Vector2(x, -H * (.86 + .16 * Effects.hh(sd + i))))
		down.append(Vector2(x, H * (.86 + .16 * Effects.hh(sd + 40 + i))))
	down.reverse()
	var q := up + down
	draw_colored_polygon(q, col)
	draw_polyline(up, edge, 3, true)
	draw_polyline(down, edge.darkened(.2), 3, true)


func _slab(o: Vector2, a: float, b: float, f: float, sd: float, cold: bool) -> void:
	if f <= .02: return
	var q := PackedVector2Array()
	for i in 8: q.append(o + Vector2(cos(TAU * i / 8) * a, sin(TAU * i / 8) * b) * f * (.9 + .22 * Effects.hh(sd + i)))
	draw_colored_polygon(q, Color("#5b524d").lerp(Color("#c4481a"), (1 - f) * .6))
	q.append(q[0])
	draw_polyline(q, Color("#1c1513") if not cold else Color("#a9dcef"), 2.4, true)
	draw_line(o + Vector2(-a * .5, -b * .2) * f, o + Vector2(a * .4, -b * .35) * f, Color(1, 1, 1, .18 if not cold else .5), 2, true)


## Over the people: mist, foam, sparks, and the glow of a place that can answer while the book is raised.
func _draw_over() -> void:
	if Run.P == null: return
	for f in fx:
		var u: float = f.t / f.life
		var a := clampf(minf(u * 5, (1 - u) * 3), 0, 1)
		var t: Vector2 = f.n.orthogonal()
		match f.do:
			"fog", "steam":
				for i in 16:
					var h := Effects.hh(i * 3.7)
					_over.draw_circle(f.p + t * (h - .5) * 420 + f.n * (Effects.hh(i * 9.1) - .5) * site.w + Vector2(14 * sin(Run.time * .6 + i), -(50 * u if f.do == "steam" else 0.0)), 34 + 26 * h, Color(1, 1, 1, .1 * a))
			"foam":
				for i in 9:
					var o: Vector2 = f.p + t * ((i - 4) * 34 + 20 * u) + f.n * sin(i * 2.4) * site.w * .3
					_over.draw_arc(o, 12 + 16 * u, i, i + 2.6, 12, Color(1, 1, 1, .7 * a), 2.5, true)
			"zap", "sparks":
				if int(f.t * 24) % 3 == 2: continue
				for i in 5:
					var q := PackedVector2Array()
					for j in 7: q.append(f.p + t * ((i - 2) * 62 + (j - 3) * 13) + f.n * (randf() - .5) * site.w * .7)
					_over.draw_polyline(q, Color("#fff6a8", a), 2.4, true)
			"melt":
				for i in 4: _over.draw_rect(Rect2(f.p + t * (i - 1.5) * 30 - Vector2(11, 11) * (1 - u), Vector2(22, 22) * (1 - u)), Color("#8b95a3").lerp(Color("#ff8a2a"), minf(1, u * 2)))
			"fall":
				for i in 14:
					var h := Effects.hh(i * 5.3)
					_over.draw_circle(f.p + t * (h - .5) * 60 + f.n * (Effects.hh(i * 2.9) - .5) * 26, 5 * (1 - u), Color("#e8dcc0", .8 * (1 - u)))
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

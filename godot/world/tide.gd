class_name Tide
extends Node2D
## The Saltmarsh's tide (v0.122): the ground is painted dry, and the water lies over it up to where it stands now
## (marsh_water.gdshader), so it really comes in and goes out. It has two states and turns by itself, slowly; the bells turn it at
## once, so you never have to wait. Caught on the mud, you are washed to the last dry place you stood on, as in the Archive.
## The zone's map says it has one ("water": its picture of the ground, made by tools/carto/marsh.py: red the height, green what
## there is to walk on over the water, blue what stops a boat). The static part is the water and the boats; the node draws them.
## Numbers and words are in TideData.

static var w := {}
static var phase := 0.0
## A saved game coming back: the boats are where you left them (coming in by a road, somebody has taken them home).
static var waking := false


static func T(s: String) -> String: return TranslationServer.translate(s)
static func on(zone: Zone) -> bool: return zone != null and w.get("zone") == zone and is_instance_valid(w.zone)
static func swims(e: Enemy) -> bool: return e.def.id in TideData.SWIM
static func aboard() -> bool: return w.get("on", -1) >= 0 and on(Run.zone)


static func lay(zone: Zone) -> void:
	w = {}
	var back := waking
	waking = false
	if not zone.map.has("water"): return
	var q: Dictionary = zone.map.water
	var tex: Texture2D = load(q.img)
	var im := tex.get_image()
	if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGB8)
	w = {"zone": zone, "px": im.get_data(), "wide": im.get_width(), "tall": im.get_height(), "fine": im.get_width() / zone.size.x, "knots": q.knots, "boats": [], "on": -1, "safe": Vector2.ZERO, "sink": 0.0, "going": 0}
	phase = 0.0
	var pane := ColorRect.new()
	pane.name = "Water"
	pane.size = zone.size
	pane.z_index = -9
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://world/marsh_water.gdshader")
	m.set_shader_parameter("ground", tex)
	m.set_shader_parameter("told", Vector4(q.knots[0][0], q.knots[0][1], q.knots[0][2], q.knots[0][3]))
	m.set_shader_parameter("heights", Vector4(q.knots[1][0], q.knots[1][1], q.knots[1][2], q.knots[1][3]))
	m.set_shader_parameter("squares", zone.size / Heights.TILE)
	m.set_shader_parameter("level", level())
	pane.material = m
	w.pane = m
	zone.add_child(pane)
	var mist := ColorRect.new()
	mist.name = "Mist"
	mist.position = Vector2(112, 56) * Heights.TILE
	mist.size = Vector2(70, 48) * Heights.TILE
	mist.z_index = 5
	mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mm := ShaderMaterial.new()
	mm.shader = preload("res://world/marsh_mist.gdshader")
	mm.set_shader_parameter("squares", Vector2(70, 48))
	mist.material = mm
	zone.add_child(mist)
	var kept: Array = Save.d.get("boats", []) if back else []
	for i in q.boats.size():
		var at := Vector2(q.boats[i][0], q.boats[i][1])
		var b := {"p": _afloat(at), "ang": PI / 2, "v": Vector2.ZERO, "t": 0.0}
		if i < kept.size():
			b.p = Vector2(kept[i][0], kept[i][1])
			b.ang = float(kept[i][2])
		w.boats.append(b)
	# (one that is yours, v0.128)
	if Knell.own_boat(): launch(_afloat(Knell.sq(KnellData.LANDINGS[0])) if q.boats.size() >= kept.size() else Vector2(kept[-1][0], kept[-1][1]))
	var view := Tide.new()
	view.name = "Tide"
	view.z_index = 1
	zone.add_child(view)
	var words := Words.new()
	words.z_index = 7
	words.visibility_layer = GameWorld.LABELS
	zone.add_child(words)


## A boat of your own, with its stripe, quicker than the rest.
static func launch(at: Vector2) -> void:
	if w.has("mine"): return
	w.mine = w.boats.size()
	w.boats.append({"p": at, "ang": PI / 2, "v": Vector2.ZERO, "t": 0.0})


# ---------------------------------------------------------------- the water

static func cycle() -> float: return TideData.TIDE.low + TideData.TIDE.rise + TideData.TIDE.high + TideData.TIDE.fall
static func levels() -> Dictionary: return Surge.levels(TideData.AFTER if Save.d.seals.has("tides") else TideData.LEVEL)      # (the great tide, v0.129)


## How high the water stands now.
static func level() -> float:
	var q: Dictionary = TideData.TIDE
	var l := levels()
	var t := phase - float(q.low)
	if t < 0: return l.low
	if t < q.rise: return lerpf(l.low, l.high, smoothstep(0, 1, t / q.rise))
	t -= q.rise
	if t < q.high: return l.high
	return lerpf(l.high, l.low, smoothstep(0, 1, (t - q.high) / q.fall))


## The ground's picture at a point, between its texels: 0 the height, as it is told; 1 what there is over the water; 2 what stops a boat.
static func _read(p: Vector2, ch: int) -> float:
	var u: Vector2 = p * w.fine - Vector2(.5, .5)
	var x := clampi(floori(u.x), 0, w.wide - 2)
	var y := clampi(floori(u.y), 0, w.tall - 2)
	var f := (u - Vector2(x, y)).clamp(Vector2.ZERO, Vector2.ONE)
	var px: PackedByteArray = w.px
	var i: int = (y * w.wide + x) * 3 + ch
	var j: int = i + w.wide * 3
	return lerpf(lerpf(px[i], px[i + 3], f.x), lerpf(px[j], px[j + 3], f.x), f.y)


static func ground(p: Vector2) -> float:
	var r := _read(p, 0)
	var k: Array = w.knots
	for i in 3: if r <= k[0][i + 1]: return remap(r, k[0][i], k[0][i + 1], k[1][i], k[1][i + 1])
	return k[1][3]


static func deck(p: Vector2) -> bool: return _read(p, 1) > 110 and not Sinking.gone(p) and not ReedNight.hole(p) and not Witch.hole(p) and not Witch.lost(p) and not Surge.sunk(p) or Sinking.frozen(p) or Witch.plate(p)


## How much water stands over the ground here; none on planks, on her ice or on what magic has laid across the river.
static func depth(zone: Zone, p: Vector2) -> float:
	if not on(zone) or deck(p): return 0.0
	if Witch.hole(p) or Surge.sunk(p): return 1.0
	var d := maxf(0, level() - ground(p))
	if d <= 0: return 0.0
	match Crossing.dry(zone, p):
		2: return 0.0
		1: return minf(d, TideData.DEEP * .7)
	return d


static func deep(zone: Zone, p: Vector2) -> bool: return depth(zone, p) > TideData.DEEP
static func wades(zone: Zone, p: Vector2) -> bool: return depth(zone, p) > TideData.WADE


## You don't walk into deep water (dashing or thrown, you go over it, or into it).
static func gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float, thrown: bool) -> Vector2:
	if not on(zone) or thrown or v == Vector2.ZERO or (Run.P != null and p == Run.P.position and aboard()) or deep(zone, p): return v
	if not deep(zone, p + v * dt + v.normalized() * r * .6): return v
	# along the shore, whichever way it runs
	for a: float in [.4, -.4, .8, -.8, 1.2, -1.2]:
		var n := v.rotated(a) * cos(a)
		if not deep(zone, p + n * dt + n.normalized() * r * .6): return n
	return Vector2.ZERO


static func update(world: GameWorld, dt: float) -> void:
	if not on(world.zone): return
	var P := world.player
	var was := level()
	phase = fmod(phase + dt, cycle())
	var now := level()
	var going := signi(roundi((now - was) * 1e5))
	if going > 0 and w.going <= 0 and not w.has("rung") and not deck(P.position) and ground(P.position) < levels().high: Run.toast(T(TideData.IN), Color("#bfe4ff"))
	if going != w.going:
		w.going = going
		Heights._flow_from = Vector2i(-1, -1)
		if going == 0: w.erase("rung")
		else: Knell.tide(going)
	w.pane.set_shader_parameter("level", now)
	for i in w.boats.size(): _settle(w.boats[i], i == w.on, dt)
	if aboard(): return
	_wet(P, dt)


static func _wet(P: Player, dt: float) -> void:
	var d := depth(w.zone, P.position)
	if d > TideData.WADE: P.st.water = maxf(P.st.water, .5)
	# the last place you stood where no tide comes
	if d == 0 and (deck(P.position) or ground(P.position) > levels().high + .02) and Crossing.dry(w.zone, P.position) == 0: w.safe = P.position
	if d <= TideData.DEEP or Vector2(P.kx, P.ky).length() > 250:
		w.sink = 0.0
		return
	w.sink += dt
	if w.sink < TideData.SINK: return
	w.sink = 0.0
	P.hp = maxf(1, P.hp - P.max * TideData.SWEPT)
	Run.ring(P.x, P.y, 60, Color("#9fd0ff"), .5)
	Sound.play("hit_water", P.position)
	Grip.let_go()
	P.position = w.safe if w.safe != Vector2.ZERO else w.zone.spawn_point()
	P.kx = 0
	P.ky = 0
	P.slide = Vector2.ZERO
	P.iframes = maxf(P.iframes, 1.0)
	Run.fade = maxf(Run.fade, .8)
	Run.toast(T(TideData.SWEPT_SAY), Color("#9fd0ff"))


# ---------------------------------------------------------------- the boats

## Would a boat float with its middle here, the water at this level?
static func floats(p: Vector2, lv: float) -> bool:
	if not Rect2(Vector2.ONE * 40, w.zone.size - Vector2.ONE * 80).has_point(p) or Beacon.ship(p) or Hermit.bars(p): return false
	for o: Vector2 in [Vector2.ZERO, Vector2(24, 0), Vector2(-24, 0), Vector2(0, 24), Vector2(0, -24)]:
		if lv - ground(p + o) < TideData.FLOAT or _read(p + o, 1) > 127 or _read(p + o, 2) > 127: return false
	return true


## The nearest place to p where there is always water enough.
static func _afloat(p: Vector2) -> Vector2:
	for d in range(0, 1200, 16):
		for i in (1 if d == 0 else 24):
			var q := p + Vector2.from_angle(TAU * i / 24) * d
			if floats(q, levels().low): return q
	return p


## As the water leaves, a boat goes out with it, so there is always one you can use.
static func _settle(b: Dictionary, mine: bool, dt: float) -> void:
	b.t += dt
	if Knell.on() and Knell.afloat() == false and Knell.bell().distance_to(b.p) < KnellData.MOORED: return      # (left by the bell, it waits there on the mud)
	if floats(b.p, level() - .02):
		b.erase("to")
		return
	if not b.has("to"): b.to = _afloat(b.p)
	b.p = b.p.move_toward(b.to, 95 * dt)
	if mine: Run.P.position = b.p


## You, rowing: the boat gathers way slowly, keeps some of it and stops against what it can't pass. False on foot.
static func sail(P: Player, mv: Vector2, dt: float) -> bool:
	if not aboard(): return false
	var b: Dictionary = w.boats[w.on]
	b.v += (mv * TideData.ROW * (1.3 if P.running else 1.0) * (KnellData.DRAG if Knell.towing() else HermitData.DRAG if Hermit.towing() else KnellData.FAST if w.on == w.get("mine", -1) else 1.0) * Combat.speed_factor(P, false) - b.v) * minf(1.0, TideData.WAY * dt)
	var go: Vector2 = b.v * dt
	var lv := level()
	if floats(b.p + go, lv): b.p += go
	else:
		var went := false
		for a: float in [.4, -.4, .8, -.8, 1.2, -1.2]:
			var n: Vector2 = go.rotated(a) * cos(a)
			if floats(b.p + n, lv):
				b.p += n
				b.v = b.v.lerp(n / dt, .2)
				went = true
				break
		if not went: b.v *= .5
	if b.v.length() > 14: b.ang = lerp_angle(b.ang, b.v.angle(), minf(1.0, 3.0 * dt))
	P.position = b.p
	P.velocity = Vector2.ZERO
	P.kx = 0
	P.ky = 0
	P.slide = Vector2.ZERO
	return true


## Where you would step out of the boat: toward where you look first, on something you can stand on; or null.
static func ashore() -> Variant:
	var P := Run.P
	var face := (P.aim - P.position).angle()
	var best = null
	var bd := INF
	for d: float in [44.0, 58.0, 74.0, TideData.STEP]:
		for i in 16:
			var u := Vector2.from_angle(TAU * i / 16)
			var q := P.position + u * d
			if depth(w.zone, q) > TideData.DEEP * .75 or w.zone.bad_step(q, P.r + 1): continue
			var far := d + absf(wrapf(u.angle() - face, -PI, PI)) * 22
			if far < bd:
				bd = far
				best = q
	return best


static func near(p: Vector2) -> String:
	if not on(Run.zone): return ""
	if aboard(): return "tide:out" if ashore() != null else "tide:row"
	for i in TideData.BELLS.size(): if p.distance_to(bell(i)) < TideData.NEAR: return "tide:bell:%d" % i
	for i in w.boats.size(): if p.distance_to(w.boats[i].p) < TideData.REACH: return "tide:boat:%d" % i
	# (the water has risen since you left it: from the edge, by its rope)
	for i in w.boats.size(): if p.distance_to(w.boats[i].p) < TideData.BY_ROPE and depth(w.zone, w.boats[i].p) > TideData.DEEP: return "tide:boat:%d" % i
	return ""


static func bell(i: int) -> Vector2: return Vector2(TideData.BELLS[i][0], TideData.BELLS[i][1])


static func use(what: String) -> void:
	var a := what.split(":")
	var P := Run.P
	match a[1]:
		"bell": _ring(int(a[2]))
		"boat":
			Grip.let_go()
			w.on = int(a[2])
			var b: Dictionary = w.boats[w.on]
			b.v = Vector2.ZERO
			P.position = b.p
			Sound.play("hit_water", b.p, -8.0)
			_keep()
		"out":
			var q = ashore()
			if q == null: return
			w.on = -1
			P.position = q
			P.slide = Vector2.ZERO
			Sound.play("step", q)
			_keep()


static func _keep() -> void:
	Save.d.boats = w.boats.map(func(b): return [b.p.x, b.p.y, b.ang])
	Save.save()


## The bell: the sea answers it.
static func _ring(i: int) -> void:
	var q: Dictionary = TideData.TIDE
	Sound.play("bell", bell(i), 0.0, .75)
	w.rung = true
	w.swing = {"i": i, "t": 0.0}
	if phase < q.low:
		phase = q.low
		Run.toast(T(TideData.RISING), Color("#bfe4ff"))
	elif phase >= q.low + q.rise and phase < q.low + q.rise + q.high:
		phase = q.low + q.rise + q.high
		Run.toast(T(TideData.FALLING), Color("#bfe4ff"))
	else: Run.toast(T(TideData.TURNING), Color("#c99a66"))


## For the tests and the F1 panel: the tide as you want it, at once.
static func set_high(high: bool) -> void:
	phase = TideData.TIDE.low + TideData.TIDE.rise if high else 0.0


# ---------------------------------------------------------------- drawing

## The marsh's flat boats (the Cartographer's, v0.131): how big they are drawn, and one of them, bow to `a`, with a stripe if it is yours.
const PUNT := .6
static var _pics := {}
static func pic(n: String) -> Texture2D:
	if not _pics.has(n): _pics[n] = load("res://assets/marsh/%s.webp" % n)
	return _pics[n]


static func punt(ci: CanvasItem, p: Vector2, a: float, what := "hull", paint := Color.TRANSPARENT, wet := true) -> void:
	var t := pic("punt-hull" if what == "hull" else what)
	if wet:
		ci.draw_set_transform(p + Vector2(5, 7), a + PI / 2, Vector2.ONE * PUNT)
		ci.draw_texture(t, -t.get_size() / 2, Color(0, .05, .1, .28))
	ci.draw_set_transform(p, a + PI / 2, Vector2.ONE * PUNT)
	ci.draw_texture(t, -t.get_size() / 2)
	if paint.a > 0:
		var s := pic("punt-stripe")
		ci.draw_texture(s, -s.get_size() / 2, paint)
	ci.draw_set_transform(Vector2.ZERO)


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or w.get("zone") != get_parent(): return
	var here := get_canvas_transform().affine_inverse() * get_viewport_rect()
	if w.has("swing"):
		w.swing.t += get_process_delta_time()
		if w.swing.t > 1.6: w.erase("swing")
		else: for r in 3: draw_arc(bell(w.swing.i), 26 + (w.swing.t * 90 + r * 24), 0, TAU, 40, Color(.95, .9, .7, .35 * (1 - w.swing.t / 1.6)), 2.0, true)
	for i in w.boats.size():
		var b: Dictionary = w.boats[i]
		if not here.grow(120).has_point(b.p): continue
		var fast: float = clampf(b.v.length() / TideData.ROW, 0, 1) if i == w.on else 0.0
		# its wake, two lines that open behind it
		if fast > .1:
			for side in [-1, 1]:
				var line := PackedVector2Array()
				for n in 7: line.append(b.p + Vector2.from_angle(b.ang) * (30 - n * 17) + Vector2.from_angle(b.ang + PI / 2) * side * (10 + n * 5.5 + sin(b.t * 5 + n) * 1.5))
				draw_polyline(line, Color(.93, .97, .95, .38 * fast), 2.2, true)
		var bob := sin(b.t * 1.3 + i * 2.0)
		Tide.punt(self, b.p, b.ang + bob * .02, "hull", Color(MagicData.ELEMENTS[Save.d.first].c) if i == w.get("mine", -1) else Color.TRANSPARENT)
		# the pole, only in your hands: you lean on it and it stays behind
		if i == w.on:
			var beat: float = (.5 + .5 * sin(b.t * 3.4)) * fast
			draw_set_transform(b.p + Vector2(4 - 34 * beat, 27).rotated(b.ang), b.ang + PI / 2 + .1 + .22 * beat, Vector2.ONE * PUNT)
			var pole := Tide.pic("punt-pole")
			draw_texture(pole, -pole.get_size() / 2)
		draw_set_transform(Vector2.ZERO)


class Words extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Run.quiet or Run.P == null or Conjure.is_open() or not Run.talk_to.begins_with("tide:"): return
		var key := {"key": Controls.prompt("interact")}
		var a := Run.talk_to.split(":")
		match a[1]:
			"bell": _say(tr(TideData.BELL_SAY).format(key), Tide.bell(int(a[2])) + Vector2(0, -44))
			"boat": _say(tr(TideData.BOARD).format(key), Tide.w.boats[int(a[2])].p + Vector2(0, -62))
			"out": _say(tr(TideData.LAND).format(key), Run.P.position + Vector2(0, -62))

	func _say(s: String, p: Vector2) -> void: Look.wtext(self, Look.BODY, 14, s, p, Color("#ffd76a"))

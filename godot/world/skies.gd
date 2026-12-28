class_name Skies
extends Node2D
## How it all ends up (v0.147; places and numbers in SkiesData, words in SkiesWords). Once the bird of the Galecrag has flown there is rain
## again: it comes off the mountain, goes over Hollowmere and ends on the ash, and things grow there. The wind goes east without a gust, and
## the cloud is there only when it rains. Nailed, all goes on as before; and sold, there is no wind anywhere, and the cloud comes down.
##
## Save.d.skies: wet, when you first came to each place with rain in it; left: those who lost their houses have gone down; feast: you have
## been at it; told: who has said the first thing they had to say of it.

static var w := {}
static var _full = null
static var _soft: Texture2D
var _air: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SkiesData.T
static func _is() -> bool: return Save.d.get("skies") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("skies")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.skies = {}
	Save.d.skies.merge({"wet": {}, "left": false, "feast": false, "told": [], "turn": {}})
	_full = Save.d.skies
	return _full
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)


## "" while it isn't settled; "ready" / "late", she flew; "nailed"; "sold", and the last of the wind gone.
static func how() -> String:
	if Storm.state() == "done": return Storm.end()
	if Nest.chain() == "nailed": return "nailed"
	return "sold" if still() else ""
static func flown() -> bool: return Storm.state() == "done"
static func still() -> bool: return Nest.chain() == "sold" and Nest.breath() <= 0
## Those who lost their house live in Hollowmere.
static func moved() -> bool: return _is() and Save.d.skies.get("left", false)
static func burnt() -> bool: return Spill.end() == "farm"
## The young one sits on Hollowmere's well.
static func bird() -> bool: return flown() and Chick.friend()


# ---------------------------------------------------------------- the rain

## How much of it there is here now, 0 to 1.
static func rain() -> float: return w.rain if on() else 0.0
static func _wants(zone_id: String) -> bool:
	if not flown() or not SkiesData.ZONES.has(zone_id): return false
	# (nothing of anybody else's night is rained on)
	if Flow.mode() != "" or Spill.mode() != "" or Herd.mode() != "" or Sight.night: return false
	var now: float = Save.d.played
	if now - float(_d().wet.get(zone_id, -1e9)) < SkiesData.FIRST: return true
	return fposmod(now - SkiesData.ZONES[zone_id], SkiesData.ROUND) < SkiesData.RAINS


## (Peaks) How much is left of the cloud: with her free it only comes with the rain.
static func veil() -> float:
	if not flown(): return 1.0
	return 1.0 if Storm.mode() == "out" else rain()
## (Peaks) How far down it hangs, and how little you see in it.
static func lower() -> float: return SkiesData.HANGS_LOWER if still() else 0.0
static func thicker() -> float: return SkiesData.THICKER if still() else 1.0


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	var id: String = zone.def.id
	var h := how()
	if h == "" or id not in [SkiesData.CRAG, SkiesData.HUB, SkiesData.ASH] or id == SkiesData.CRAG and not Peaks.on(): return
	var d := _d()
	if h == "late" and id != SkiesData.CRAG and not d.left:
		d.left = true
		Save.save()
	w = {"world": world, "zone": zone, "how": h, "t": 0.0, "rain": 0.0, "barrels": [], "feast": false, "fell": 0.0, "look": 0.0, "say": "", "say_t": 0.0, "puffs": [], "next": 0.0}
	if flown() and SkiesData.ZONES.has(id):
		if not d.wet.has(id) and Storm.mode() != "out":
			d.wet[id] = Save.d.played
			Run.toast(T(SkiesWords.RAINED[id]), Color("#cfe4f4"))
		w.rain = 1.0 if _wants(id) else 0.0
	if id == SkiesData.CRAG:
		if h == "ready": _barrels(zone)
		if h == "sold" and not d.feast:
			d.feast = true
			w.feast = true
			Run.toast(T(SkiesWords.FEASTING), Color("#ffe9c0"))
			Save.save()
	var v := Skies.new()
	v.name = "Skies"
	v.z_as_relative = false
	v.z_index = 1
	zone.add_child(v)
	v._air = v._layer(7, v._draw_air)
	v._words = v._layer(9, v._draw_words)
	v._words.visibility_layer = GameWorld.LABELS
	if id == SkiesData.ASH and flown(): v._green(zone)


## One under the eaves of each house, at whichever corner has room for it.
static func _barrels(zone: Zone) -> void:
	for h in 8:
		if Storm.roofs().has(h): continue
		var q: Array = zone.map.turned[h]
		for c in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var p: Vector2 = Vector2(q[0], q[1]) + (c * (Vector2(q[2], q[3]) / 2 + Vector2(-4, 21))).rotated(deg_to_rad(q[4]))
			if Heights.in_void(zone, p) or not Heights.level(zone, p) >= 0: continue
			if range(8).any(func(k): return Heights.in_void(zone, p + Vector2.from_angle(TAU * k / 8) * 46)): continue
			if Storm.sq(StormData.DOORS[h]).distance_to(p) < 62 or StormData.TIES.any(func(x): return x.at.any(func(a): return sq(a).distance_to(p) < 34)): continue
			Deep._disc(zone, p, SkiesData.BARREL, Storeys.walk(0))
			w.barrels.append(p)
			break


# ---------------------------------------------------------------- people

static func absent(id: String, zone: Zone) -> bool:
	if zone == null or not SkiesData.GONE_DOWN.has(id): return false
	if zone.id == SkiesData.HUB: return not moved() and not id in SkiesData.CHILDREN
	return moved() and zone.id == SkiesData.CRAG


static func home(id: String) -> Variant:
	# (asked before this is laid out too, so that nobody is seen walking to the table)
	var feast: bool = w.feast if on() else Run.zone != null and Run.zone.def.id == SkiesData.CRAG and how() == "sold" and not _d().feast
	if feast and StormData.SEATS.has(id): return sq(StormData.SEATS[id])
	if on() and w.zone.def.id == SkiesData.HUB and moved() and SkiesData.GONE_DOWN.has(id): return Vector2(SkiesData.GONE_DOWN[id][0], SkiesData.GONE_DOWN[id][1])
	return null


## (Calma) What they say up there now, or what they were saying.
static func feasting() -> bool: return on() and w.feast
static func says(id: String, was: Array) -> Array:
	return SkiesWords.LEFT[id] if moved() and SkiesWords.LEFT.has(id) else was


static func talk(id: String, n: Dictionary, close: Callable, _reopen: Callable) -> Dictionary:
	var h := how()
	if h == "" or n.is_empty() or Run.zone == null: return {}
	var W := SkiesWords
	var here: String = Run.zone.def.id
	var d := _d()
	if here == SkiesData.HUB and moved():
		if id == "isa": return Quests._say(n, _turn(id, W.ISA), [{"label": T(W.LEAVE), "fn": close}])
		if W.SILENT.has(id): return Quests._say(n, T(W.SILENT[id]), [{"label": T(W.LEAVE), "fn": close}])
	if Karma.hostile(here): return {}
	var bye := [{"label": T("Farewell"), "fn": close}]
	if id == "bram":
		if d.get("bram", 0) == 0 or Run.rand() < .7:
			d.bram = 1
			return Quests._say(n, _turn("bram" + h, W.BRAM[h if h != "ready" else "bird" if bird() else "alone"]), bye)
		return {}
	if id == "odo" and W.ODO.has(h) and Kite.home("odo") == null and not d.told.has("odo2" + h):
		var k: int = int(d.turn.get("odo" + h, 0))
		if k == 1: d.told.append("odo2" + h)
		return Quests._say(n, _turn("odo" + h, W.ODO[h]), bye)
	if d.told.has(id + h) or not _free(id): return {}
	var s := ""
	if flown():
		s = W.FIRST.late.get(id, "") if h == "late" else ""
		if s == "" and burnt(): s = W.BLACK.get(id, "")
		if s == "": s = W.FIRST.rain.get(id, "")
	else: s = W.FIRST[h].get(id, "")
	if s == "": return {}
	d.told.append(id + h)
	Save.save()
	return Quests._say(n, T(s), bye)


## Nobody stops in the middle of something of their own to talk about the weather.
static func _free(id: String) -> bool:
	if id in ["wenna", "wat", "nell", "bess", "bryn"]:
		var f = Troubles.state("dryfield")
		return Flow.over() and not (f != null and f.get("razed", false)) and Flow.mode() == "" and Spill.mode() == ""
	return Spill.mode() == "" and Herd.mode() == ""


static func _turn(id: String, list: Array) -> String:
	var k: int = int(_d().turn.get(id, 0))
	_d().turn[id] = k + 1
	return T(list[k % list.size()])


# ---------------------------------------------------------------- what you can do

static func well() -> Vector2: return Vector2(SkiesData.WELL[0], SkiesData.WELL[1])
static func perch() -> Vector2: return well() + Vector2(6, -SkiesData.RIM)
static func at_well() -> bool: return on() and w.zone.def.id == SkiesData.HUB and bird()
## Her feather lies on the mountain until you take it.
static func lies() -> Vector2:
	if not on() or w.zone.def.id != SkiesData.CRAG or not flown() or Artifacts.has("feather"): return Vector2.ZERO
	return sq(SkiesData.FEATHER[Storm.end()])


static func near(p: Vector2) -> String:
	if not on() or Run.fight > 0: return ""
	if lies() != Vector2.ZERO and w.fell >= SkiesData.DRIFTS and p.distance_to(lies()) < 80: return "skies:feather"
	for q in w.barrels: if p.distance_to(q) < 46: return "skies:barrel"
	if at_well() and p.distance_to(well()) < SkiesData.NEAR: return "skies:bird"
	return ""
static func prompt(what: String) -> String: return SkiesWords.P_FEATHER if what == "skies:feather" else SkiesWords.P_BARREL if what == "skies:barrel" else SkiesWords.P_BIRD


static func use(what: String) -> void:
	match what:
		"skies:feather":
			Artifacts.give("feather")
			Run.ring(Run.P.x, Run.P.y, 70, Color("#f2f8fc"), .6)
		"skies:barrel": _say(T(SkiesWords.BARREL))
		"skies:bird":
			w.look = 1.6
			_say(_turn("well", SkiesWords.BIRD).format({"name": Chick.name_()}))
			Sound.play("gust_warn", perch(), -2, 2.1)


static func _say(s: String) -> void:
	w.say = s
	w.say_t = 0.0


# ---------------------------------------------------------------- each frame

## (GameWorld) After Storm: its last night becomes the first of this.
static func update(dt: float) -> void:
	if not on():
		if Storm.mode() == "out" and Run.zone != null: lay(Storm.w.world, Run.zone)
		return
	w.t += dt
	w.look = maxf(0, w.look - dt)
	if w.say != "":
		w.say_t += dt
		if w.say_t > 8 or w.say_t > 2.5 and Run.P.move != Vector2.ZERO: w.say = ""
	var out := Storm.mode() == "out"
	w.rain = move_toward(w.rain, 1.0 if not out and _wants(w.zone.def.id) else 0.0, dt / SkiesData.COMES)
	if w.rain > 0 and w.zone.def.id == SkiesData.ASH: _hisses(dt)
	if lies() != Vector2.ZERO and Run.mode == "play" and (w.fell > 0 or Run.P.position.distance_to(lies()) < 560 and w.t > 2.5):
		if w.fell == 0: Run.toast(T(SkiesWords.FELL), Color("#f2f8fc"))
		w.fell = minf(SkiesData.DRIFTS, w.fell + dt)


## Where a drop falls on the lava.
static func _hisses(dt: float) -> void:
	for q in w.puffs: q.t += dt
	w.puffs = w.puffs.filter(func(q): return q.t < 1.3)
	w.next -= dt
	if w.next > 0: return
	w.next = .05
	for i in 3:
		var p: Vector2 = Run.P.position + Vector2(randf_range(-760, 760), randf_range(-430, 430))
		if w.zone.in_lava(p): w.puffs.append({"p": p, "t": 0.0, "r": randf_range(9, 20)})


# ---------------------------------------------------------------- drawing (stand-ins)

func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


static func soft() -> Texture2D:
	if _soft != null: return _soft
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0, .5, 1])
	gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, .5), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = gr
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5, .5)
	tex.fill_to = Vector2(1, .5)
	_soft = tex
	return _soft


func _here() -> bool: return on() and Run.P != null and is_same(w.zone, get_parent())
func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _air, _words]: n.queue_redraw()
	_air.modulate = Daytime.tint(w.zone)


static func _sees(p: Vector2) -> bool: return Run.P.position.distance_to(p) < 1300


func _draw() -> void:
	if not _here(): return
	match w.zone.def.id:
		SkiesData.CRAG:
			for p in w.barrels: if _sees(p): _barrel(p)
		SkiesData.HUB:
			if moved(): _poles(Vector2(SkiesData.LINE[0][0], SkiesData.LINE[0][1]), Vector2(SkiesData.LINE[1][0], SkiesData.LINE[1][1]), self)


func _barrel(p: Vector2) -> void:
	var r := SkiesData.BARREL
	draw_circle(p + Vector2(4, 6), r, Color(0, 0, 0, .28), true, -1, true)
	draw_circle(p, r, Color("#241a11"), true, -1, true)
	draw_circle(p, r - 1.8, Color("#8a6640"), true, -1, true)
	draw_arc(p, r - 3.4, 0, TAU, 28, Color("#55565a"), 1.8, true)
	draw_circle(p, r - 5, Color("#1f2a33"), true, -1, true)
	draw_circle(p, r - 6, Color("#5f8ba6"), true, -1, true)
	draw_arc(p, r - 8.5, 3.6, 5.2, 10, Color(1, 1, 1, .55), 1.4, true)
	if rain() > 0 or Storm.mode() == "out":
		var k := fmod(w.t * 1.7 + p.x, 1.0)
		draw_arc(p + Vector2(sin(p.y) * 2, 1), 1 + 6 * k, 0, TAU, 14, Color(1, 1, 1, .6 * (1 - k)), 1.2, true)


## A string of flags between two poles.
func _poles(a: Vector2, z: Vector2, ci: Node2D) -> void:
	_flags(ci, a, z)
	for p in [a, z]:
		ci.draw_circle(p + Vector2(3, 4), 7, Color(0, 0, 0, .3), true, -1, true)
		ci.draw_circle(p, 7, Color("#33281a"), true, -1, true)
		ci.draw_circle(p, 5.4, Color("#8a6640"), true, -1, true)
		ci.draw_circle(p, 2.6, Color("#b48a58"), true, -1, true)


static func _flags(ci: Node2D, a: Vector2, z: Vector2) -> void:
	var d := a.direction_to(z)
	var n := d.orthogonal()
	if n.y < 0: n = -n
	var L := a.distance_to(z)
	var line := PackedVector2Array()
	for i in 21: line.append(a.lerp(z, i / 20.0) + n * sin(PI * i / 20.0) * L * .05)
	ci.draw_polyline(line, Color("#33281a"), 3.6, true)
	ci.draw_polyline(line, Color("#b59a68"), 2.0, true)
	for i in range(1, int(L / 25)):
		var u := i * 25.0 / L
		var p := a.lerp(z, u) + n * sin(PI * u) * L * .05
		var c := Color(PeaksData.FLAGS[i % 5])
		# (blown out to the east; or, with no wind, hanging: from above, little more than their edge)
		var fly: Vector2 = n * 7.0 + d * .8 if still() else (Vector2.RIGHT * 17 + n * 7).rotated(.16 * sin(w.t * 6 + i))
		ci.draw_colored_polygon(PackedVector2Array([p - d * 7, p + d * 7, p + fly + d * (4.5 if still() else 0.0)]), Color("#2a2018"))
		ci.draw_colored_polygon(PackedVector2Array([p - d * 5.4, p + d * 5.4, p + fly * .84 + d * (3.0 if still() else 0.0)]), c.darkened(.12) if still() else c)


func _box() -> Rect2: return (get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()).grow(40)


func _draw_air() -> void:
	if not _here(): return
	var id: String = w.zone.def.id
	if id == SkiesData.CRAG and still():
		for q in SkiesData.STRINGS: if _sees(sq(q[0])): _poles(sq(q[0]), sq(q[1]), _air)
	if at_well() and _sees(well()): _her()
	if lies() != Vector2.ZERO and w.fell > 0: _down()
	for q in w.puffs:
		var k: float = q.t / 1.3
		var r: float = q.r * (.6 + 1.8 * k)
		_air.draw_texture_rect(soft(), Rect2(q.p + Vector2(16, -26) * k - Vector2(r, r), Vector2(r, r) * 2), false, Color(.93, .95, .97, .6 * sin(PI * minf(1, k * 1.15 + .1))))
	if w.rain > 0: _rain(_box(), w.rain)


## Her feather, rocking from side to side as it comes down.
func _down() -> void:
	var k: float = w.fell / SkiesData.DRIFTS
	var h := 1 - k
	var p := lies() + Vector2(sin(w.fell * 2.1) * 70, 0) * h
	var a := .5 + sin(w.fell * 2.1 + 1.2) * .7 * h
	_air.draw_texture_rect(soft(), Rect2(p + Vector2(8, 10) - Vector2(38, 12), Vector2(76, 24)), false, Color(0, 0, 0, .26 * k))
	NestArt._feather(_air, p + Vector2(0, -190 * h) - Vector2.from_angle(a) * 34 * (1 + .6 * h), a, 68 * (1 + .6 * h), 17 * (1 + .6 * h), Color("#f4f8fb"))
	if k >= 1:
		var g := .5 + .5 * sin(w.t * 2.4)
		_air.draw_arc(p, 40, 0, TAU, 40, Color(.9, .96, 1, .25 * g), 2, true)


func _her() -> void:
	var p := perch()
	var to := Run.P.position - p
	var close := to.length() < 260
	var a := to.angle() if close else .9 + .5 * sin(w.t * .4)
	var n := "spread" if w.look > .5 else "look" if close or fmod(w.t, 5.0) > 3.8 else "sit"
	_air.draw_texture_rect(soft(), Rect2(p + Vector2(8, 12) - Vector2(32, 24), Vector2(64, 48)), false, Color(0, 0, 0, .3))
	AshArt.put(_air, "crag/chick-" + n, p, a + PI / 2, 1.05)
	if w.look > .5: for i in 5:
		var u := fmod(w.t * 1.6 + i / 5.0, 1.0)
		_air.draw_arc(p, 24 + 110 * u, i * 1.3, i * 1.3 + 1.6, 16, Color(1, 1, 1, .45 * (1 - u)), 2.2, true)


## It falls nearly straight, a little to the east.
func _rain(b: Rect2, much: float) -> void:
	_air.draw_rect(b, Color(SkiesData.DARK, SkiesData.DARK.a * much))
	var r := RandomNumberGenerator.new()
	r.seed = 4
	var d := Vector2(.14, 1)
	var span := b.size + Vector2(200, 160)
	for i in int(SkiesData.DROPS * much):
		var v := r.randf_range(900, 1250)
		var q := Vector2(r.randf() * span.x, r.randf() * span.y)
		# (it belongs to the place, not to the screen)
		var p := Vector2(fposmod(q.x + w.t * v * d.x - b.position.x, span.x), fposmod(q.y + w.t * v - b.position.y, span.y)) + b.position - Vector2(100, 80)
		_air.draw_line(p, p + d * r.randf_range(16, 32), Color(.80, .88, .96, .30), 1.5, true)
	for i in int(60 * much):
		var life := fmod(w.t * 2.4 + r.randf(), 1.0)
		var s := RandomNumberGenerator.new()
		s.seed = hash([i, floori(w.t * 2.4 + i * .137)])
		var p := b.position + Vector2(s.randf(), s.randf()) * b.size
		if Heights.has(w.zone) and Heights.in_void(w.zone, p): continue
		_air.draw_arc(p, 2 + 6 * life, 0, TAU, 12, Color(.86, .93, 1, .38 * (1 - life)), 1.2, true)


func _draw_words() -> void:
	if not _here() or Run.quiet: return
	if w.say != "": TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), w.say, minf(1, w.say_t * 5))
	elif Run.talk_to.begins_with("skies:"): Look.wtext(_words, Look.BODY, 14, T(prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 58), Color("#ffd76a"))


# ---- what grows on the ash: drawn once, in pieces, so that only those in sight cost anything

func _green(zone: Zone) -> void:
	var k := clampf((Save.d.played - float(_d().wet.get(SkiesData.ASH, 0.0))) / KarmaData.DAY / SkiesData.GROWS, 0, 1) * .6 + .4
	var way := PackedVector2Array()
	for q in SkiesData.ROAD: way.append(sq(q))
	way = NestArt._smooth(way)
	var r := RandomNumberGenerator.new()
	r.seed = 147
	var places := {}
	var put := func(p: Vector2, big: float) -> void:
		var c := Vector2i(p / 600.0)
		if not places.has(c): places[c] = []
		places[c].append([p, big, r.randi()])
	var posts: Array = zone.map.ash.stakes
	# along both sides of the road, thicker near it, in clumps
	for i in int(SkiesData.TUFTS * k):
		var j := r.randi() % (way.size() - 1)
		var n := (way[j + 1] - way[j]).normalized().orthogonal() * (1 if r.randf() < .5 else -1)
		var off := 2.5 + 5.5 * pow(r.randf(), 1.8)
		var p := way[j].lerp(way[j + 1], r.randf()) + n * off * SkiesData.T + Vector2(r.randf_range(-20, 20), r.randf_range(-20, 20))
		if range(0, posts.size() - 1, 2).any(func(m): return absf(posts[m] - p.x) < 34 and absf(posts[m + 1] - p.y) < 34): continue
		if sin(p.x * .011) + sin(p.y * .017 + p.x * .004) < -.5 or zone.in_lava(p) or zone.bad_step(p, 8): continue
		put.call(p, r.randf_range(.7, 1.25) * (1.15 - off * .06))
	# and in Wenna's field: in rows if she can sow it, anyhow if it is under the black
	var f: Array = SkiesData.FIELD
	var field = Troubles.state("dryfield")
	if burnt():
		var pool: Array = zone.map.ash.spill.pools.farm
		for i in int(230 * k): put.call(Vector2(pool[0], pool[1]) + Vector2.from_angle(r.randf() * TAU) * sqrt(r.randf()) * float(pool[2]) * .92, r.randf_range(.5, 1.1))
	elif field == null or field.state != "done":
		for y in 7: for x in 16: if r.randf() < .5 + .45 * k: put.call(Vector2(f[0] + x * f[2] / 15.0, f[1] + y * f[3] / 6.0) * SkiesData.T, .55)
	w.tufts = places.values().reduce(func(a, l): return a + l.size(), 0)
	# (what the lava left lies over the ground, and this over it)
	if burnt(): (func(): zone.move_child(self, -1)).call_deferred()
	for c in places:
		var node := _layer(-8, func(): pass)
		var list: Array = places[c]
		if burnt() and Vector2(c * 600).distance_to(sq(SkiesData.FIELD)) < 1400: node.z_index = 1
		node.draw.connect(func(): for q in list: _tuft(node, q[0], q[1], q[2]))


static func _tuft(ci: Node2D, p: Vector2, big: float, mark: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = mark
	var g := Color("#6f9a3e").lerp(Color("#9dbb55"), r.randf())
	var R := 34.0 * big
	ci.draw_texture_rect(soft(), Rect2(p - Vector2(R, R * .85), Vector2(R, R * .85) * 2), false, Color(g.darkened(.25), .42))
	for i in 13:
		# (they open outward from the middle, so it reads as a clump)
		var a := TAU * i / 13 + r.randf_range(-.3, .3)
		var root := p + Vector2.from_angle(a) * r.randf_range(1, 8) * big
		var tip := root + Vector2.from_angle(a + r.randf_range(-.5, .5)) * r.randf_range(7, 14) * big
		ci.draw_line(root + Vector2(1.5, 2), tip + Vector2(1.5, 2), Color(0, 0, 0, .18), 2.6 * big, true)
		ci.draw_line(root, tip, g.darkened(.28), 3.2 * big, true)
		ci.draw_line(root, tip, g.lightened(.08 * (i % 3)), 1.8 * big, true)
	if mark % 9 == 0:
		for i in 5: ci.draw_circle(p + Vector2.from_angle(TAU * i / 5) * 3.2 * big, 2.2 * big, Color("#f4eec8") if mark % 2 else Color("#e8b0c8"), true, -1, true)
		ci.draw_circle(p, 1.9 * big, Color("#e8a83a"), true, -1, true)


# ---------------------------------------------------------------- from the test panel

static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.erase("skies")
	Save.d.erase("artifacts")
	var h := "sold" if what in ["feast", "still"] else "nailed" if what == "nailed" else "late" if what in ["three", "down"] else "ready"
	if h in ["sold", "nailed"]:
		Nest.rehearse(world, "still" if h == "sold" else "nailed")
	else:
		Nest.rehearse(world, "loose")
		Save.d.erase("storm")
		Storm._d().merge({"state": "done", "end": h, "flown": true, "proofs": ["ivo", "soil"], "nets": [2, 2, 2, 2, 2], "cave": 2, "heap": 1.0, "all": h == "ready", "roofs": StormData.FALLS_AT.keys() if h == "late" else [3]}, true)
		Save.d.quests[StormData.QUEST] = {"state": "done", "n": 0}
		if not Save.d.seals.has("gales"): Save.d.seals.append("gales")
	Chick._d().merge({"state": "done", "name": "Vela"}, true)
	Save.d.erase("skies")      # (all that went through the mountain on its way)
	match what:
		"well", "down": return world.enter_zone(SkiesData.HUB, Vector2(1500, 1268) if what == "well" else Vector2(1700, 1360))
		"ash", "black", "greener":
			if what != "ash": _d().wet = {"cinder": Save.d.played - KarmaData.DAY * 4}
			Save.d.flow = {"state": "done", "end": FlowData.ENDS[3], "led": [[0, "gate"], [1, "sand"], [2, "crust"]]}
			if what == "black": Save.d.spill = {"state": "done", "end": "farm", "way": "farm", "head": 154.76, "begun": true}
			return world.enter_zone(SkiesData.ASH, sq([33.0, 55.6]) if what == "black" else sq([66.0, 64.4]))
		"feather":
			Artifacts.give("feather")
			Artifacts.full = 1.0
			return world.enter_zone(SkiesData.CRAG, sq([66.0, 186.0]))
	world.enter_zone(SkiesData.CRAG, sq([59.6, 79.0]) if what != "three" else sq([61.4, 91.4]))

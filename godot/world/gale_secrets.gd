class_name GaleSecrets
extends Node2D
## The Galecrag's last four secrets (v0.148; places in GaleSecretData, words in GaleSecretWords; the drawing at the end).
##
## The watchman's post: a hut that hangs from the lip of the high snow, with a notebook, a horn and a spyglass. You drop into it.
## The hawks' crag: nobody can get to it but by dashing off an edge with the wind behind (Peaks.carried), and there is an old rope down.
## The snow on the old pass: a hard blow, or the next gust once you have pulled out the post that props it, sends it over the edge.
## The shadow that isn't yours: on the cloud's white sea there are two, and you are alone. The other's is a stone mage, under the snow.
##
## Save.d.gale: post, you have been in it; book, you have read it; osk, Dagny knows; mirrors "" / "got" / "given"; snow "" / "loose" / "down";
## carter, you have looked; edric, Hesper knows; mage "" / "clean" / "sat".

static var w := {}
static var _full = null
var _roof: Node2D
var _sea: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * GaleSecretData.T
static func _is() -> bool: return Save.d.get("gale") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("gale")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.gale = {}
	Save.d.gale.merge({"post": false, "book": false, "osk": 0, "mirrors": "", "snow": "", "carter": false, "edric": false, "mage": ""})
	_full = Save.d.gale
	return _full
static func _of(k: String, no = null) -> Variant: return Save.d.gale.get(k, no) if _is() else no
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
## (The shell) Something here you could still find.
static func hidden() -> bool: return not Artifacts.has("spy") or not Chests.opened("carter") or _of("mage", "") != "sat" or not Chests.opened("hawks") and Nest.chain() != "sold"
static func holds(x: String) -> bool:
	match x:
		"post": return _of("book", false)
		"snow": return _of("snow", "") == "down"
		"mage": return _of("mage", "") == "sat"
		"given": return _of("mirrors", "") == "given"
	return false


# ---------------------------------------------------------------- laying it out

static func post(q: Array) -> Vector2: return sq(GaleSecretData.POST) + (Vector2(q[0], q[1]) * GaleSecretData.T).rotated(GaleSecretData.POST_TURN)


## Before the zone is built: the hut's floor is ground, a height below the lip, and the lip has hardly any face over it there.
static func on_map(m: Dictionary) -> void:
	if String(m.get("name", "")) != GaleSecretData.ZONE or not m.has("heights"): return
	var D := GaleSecretData
	var a := sq(D.POST_LIP[0])
	var z := sq(D.POST_LIP[1])
	for c in m.heights.cuts:
		if int(c.lv) != 7: continue
		for i in range(0, c.pts.size(), 2):
			if Vector2(c.pts[i], c.pts[i + 1]).distance_to(a) > 8: continue
			var u := a.direction_to(z)
			var mid := Geometry2D.get_closest_point_to_segment(sq(D.POST), a, z)
			var k := i / 2
			var wall: float = c.walls[k]
			var pts: Array = c.pts.slice(0, i + 2)
			for s in [-1, 1]:
				var p: Vector2 = mid + u * s * (D.POST_HALF - .12) * D.T
				pts.append_array([p.x, p.y])
			c.pts = pts + c.pts.slice(i + 2)
			c.walls = c.walls.slice(0, k + 1) + [D.POST_FOOT, wall] + c.walls.slice(k + 1)
			break
	var f := []
	for q in [[-1.5, -1.6], [1.5, -1.6], [1.5, 1.5], [-1.5, 1.5]]:
		var p := post(q)
		f.append_array([p.x, p.y])
	m.heights.cuts.append({"pts": f, "up": true, "lv": 6, "wall": 0, "walls": [0, 0, 0, 0]})


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != GaleSecretData.ZONE or not Peaks.on(): return
	var D := GaleSecretData
	w = {"world": world, "zone": zone, "t": 0.0, "roof": 1.0, "say": [], "say_t": 0.0, "hits": [], "snow": null, "k": 0.0, "slide": 1.0 if _of("snow", "") == "down" else 0.0, "crack": -1.0, "pull": 0.0, "sit": -1.0, "seen": false, "brush": 0.0, "no": -9.0}
	# the hut's rails
	for q in [[-1.42, -.1, .16, 2.9], [1.42, .1, .16, 2.9], [0, 1.24, 2.9, .16]]: _wall(zone, post([q[0], q[1]]), Vector2(q[2], q[3]) * D.T, D.POST_TURN)
	Deep._disc(zone, sq(D.MAGE), 24, Storeys.walk(0))
	if _of("snow", "") != "down":
		var b := StaticBody2D.new()
		b.collision_layer = Zone.L_WALK
		b.collision_mask = 0
		var c := CollisionPolygon2D.new()
		var pts := PackedVector2Array()
		for q in D.SNOW: pts.append(sq(q))
		c.polygon = pts
		b.add_child(c)
		zone.add_child(b)
		w.snow = b
		for q in D.SNOW_HITS: w.hits.append(Spire._stand_in(world, sq(q), D.SNOW_R, "gale-snow"))
	else: _uncovered()
	var v := GaleSecrets.new()
	v.name = "GaleSecrets"
	v.z_as_relative = false
	v.z_index = 1
	zone.add_child(v)
	v._sea = v._layer(6, v._draw_sea)
	var m := ShaderMaterial.new()
	m.shader = load("res://world/on_cloud.gdshader")
	m.set_shader_parameter("mask", load(zone.map.peaks.cloud if zone.map.has("peaks") else zone.map.cloud))
	m.set_shader_parameter("zone", zone.size)
	v._sea.material = m
	v._roof = v._layer(6, v._draw_roof)
	v._words = v._layer(9, v._draw_words)
	v._words.visibility_layer = GameWorld.LABELS


static func _uncovered() -> void: for q in [GaleSecretData.CART, GaleSecretData.CARTER]: Deep._disc(w.zone, sq(q), 34, Storeys.walk(0))


static func _wall(zone: Zone, p: Vector2, size: Vector2, turn: float) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	b.position = p
	b.rotation = turn
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = size
	c.shape = s
	b.add_child(c)
	zone.add_child(b)


# ---------------------------------------------------------------- the snow on the old pass

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "gale-snow"
static func hit(e: Enemy, el: String, _form: String) -> void:
	if not on() or w.crack >= 0 or w.slide > 0: return
	if GaleSecretData.BLOWS.has(el): return loosen(e.position)
	if Run.time - w.no < 5: return
	w.no = Run.time
	Run.txt(e.x, e.y - 30, T(GaleSecretWords.SNOW_HARD), "#cfe0f0", true, 2.4)


## It cracks, and then it goes.
static func loosen(p: Vector2) -> void:
	if w.crack >= 0 or w.slide > 0: return
	w.crack = 0.0
	Run.shake = maxf(Run.shake, 3.0)
	Sound.play("groan", p, 2, .7)


static func _goes() -> void:
	_d().snow = "down"
	for e in w.hits:
		Run.E.erase(e)
		if is_instance_valid(e): e.queue_free()
	w.hits = []
	if is_instance_valid(w.snow): w.snow.queue_free()
	Run.shake = maxf(Run.shake, 6.0)
	Sound.play("fall", sq(GaleSecretData.CART), 4, .6)
	Run.toast(T(GaleSecretWords.GOES), Color("#e8f2fa"))
	_uncovered()
	Chests.lay(w.zone)
	Save.save()


# ---------------------------------------------------------------- what you can do

static func inside(p: Vector2) -> bool:
	var q := ((p - sq(GaleSecretData.POST)) / GaleSecretData.T).rotated(-GaleSecretData.POST_TURN)
	return absf(q.x) < 1.6 and q.y > -1.6 and q.y < 1.6


static func near(p: Vector2) -> String:
	if not on() or w.sit >= 0 or Run.fight > 0 or Sled.busy() or not Run.P.hop.is_empty(): return ""
	var D := GaleSecretData
	if inside(p):
		var best := ""
		var least := D.POST_NEAR
		var all := {"book": D.BOOK, "horn": D.HORN, "up": D.IRONS, "look": D.RAIL}
		if not Artifacts.has("spy"): all.glass = D.GLASS
		for k in all: if p.distance_to(post(all[k])) < least:
			least = p.distance_to(post(all[k]))
			best = k
		return "gale:" + best if best != "" else ""
	var rope := p.distance_to(sq(D.ROPE[0]))
	if _of("mirrors", "") == "" and p.distance_to(sq(D.MIRRORS[1])) < minf(52, rope): return "gale:mirrors"
	if rope < 52: return "gale:rope"
	if p.distance_to(sq(D.ROPE[1])) < 52: return "gale:ropeup"
	if _of("snow", "") == "" and w.crack < 0 and p.distance_to(sq(D.POLE)) < 62: return "gale:pole"
	if _of("snow", "") == "down" and w.slide >= 1 and p.distance_to(sq(D.CARTER)) < 78: return "gale:carter"
	if p.distance_to(sq(D.MAGE)) < 78: return "gale:sit" if _of("mage", "") != "" else "gale:brush"
	return ""


static func use(what: String) -> void:
	if what == "gale:look": return  # (main opens it)
	var D := GaleSecretData
	var W := GaleSecretWords
	match what.get_slice(":", 1):
		"book":
			_d().book = true
			Rumours.learn("post", "paper:watch")
		"glass": Artifacts.give("spy")
		"horn":
			Sound.play("bell", Run.P.position, -2, .38)
			Run.ring(Run.P.x, Run.P.y, 420, Color("#f0dfb0", .7), 1.2)
			say([W.HORN_RAIN if Skies.flown() and not Skies.moved() else W.HORN])
		"up": Run.P.hop = {"from": Run.P.position, "to": post([-.9, -2.2]), "t": 0.0, "h": 6.0, "long": .5}
		"mirrors":
			_d().mirrors = "got"
			say([W.MIRRORS])
			Sound.play("chest", Run.P.position, -6, 1.6)
			Save.save()
		"rope":
			Run.P.hop = {"from": sq(D.ROPE[0]), "to": sq(D.ROPE[1]) + Vector2(0, 26), "t": 0.0, "h": 6.0, "long": D.SLIDES}
			Sound.play("creak", Run.P.position, 0, 1.5)
		"ropeup": say([W.ROPE_UP])
		"carter":
			if not _of("carter", false):
				_d().carter = true
				Save.save()
				Rumours.learn("halfpaid", "paper:delivery")
				say([W.CARTER])
			else: say([W.CARTER2])
		"brush":
			_d().mage = "clean"
			w.brush = 1.0
			say([W.BRUSH])
			Sound.play("step", Run.P.position, 4, .8)
			Save.save()
		"sit":
			for i in 4: Spells.release(i)
			w.sit = 0.0
			w.sit_from = Run.P.position
			say(W.SAT if _of("mage", "") == "clean" else [W.AGAIN])


static func say(s: Array) -> void:
	w.say = s.duplicate()
	w.say_t = 0.0


## (GameWorld) Sitting beside her: you wait, and nobody casts.
static func glancing() -> bool: return on() and w.sit >= 0


static func _learnt() -> void:
	_d().mage = "sat"
	var lv := Rules.level_of("wind")
	if lv >= Rules.cum_of("wind").size() - 1: Run.toast(T(GaleSecretWords.KNEW), Color("#cfe9ff"))
	else:
		Save.d.xp["wind"] = maxf(Save.d.xp.get("wind", 0.0), Rules.cum_of("wind")[lv + 1] - .01)
		Rules.gain("wind", .02, false)
		Run.toast(T(GaleSecretWords.LEARNED), Color("#cfe9ff"))
	Sound.play("learn")
	Save.save()


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	var D := GaleSecretData
	var P := Run.P
	w.t += dt
	w.brush = maxf(0, w.brush - dt)
	if not w.say.is_empty():
		w.say_t += dt
		var long: float = 4.2 if w.sit >= 0 or w.say.size() > 1 else 9.0
		if w.say_t > long or w.say_t > 2.5 and P.move != Vector2.ZERO:
			w.say.pop_front()
			w.say_t = 0.0
	var inn := inside(P.position) and P.hop.is_empty()
	w.roof = move_toward(w.roof, 0.0 if inside(P.position) else 1.0, dt * 3.5)
	if inn and not _of("post", false):
		_d().post = true
		say([GaleSecretWords.POST_IN])
		Save.save()
	# beside her
	if w.sit >= 0:
		w.sit += dt
		P.kx = 0
		P.ky = 0
		P.position = P.position.lerp(sq(D.MAGE) + Vector2(D.SEAT[0], D.SEAT[1]) * D.T, 1 - exp(-5 * dt))
		if w.sit > (D.SITS * 2 if _of("mage", "") == "clean" else D.SITS):
			if _of("mage", "") == "clean": _learnt()
			w.sit = -1.0
			P.position = w.sit_from
	# the post that props the snow
	if Run.talk_to == "gale:pole" and Input.is_action_pressed("interact") and P.move == Vector2.ZERO:
		w.pull += dt
		if w.pull >= D.PULL_FOR:
			_d().snow = "loose"
			Run.toast(T(GaleSecretWords.POLE_OUT if Nest.breath() > 0 else GaleSecretWords.POLE_CALM), Color("#e8f2fa"))
			Sound.play("groan", sq(D.POLE), -2, 1.1)
			Save.save()
	else: w.pull = maxf(0, w.pull - dt * 2)
	if _of("snow", "") == "loose" and w.crack < 0 and P.position.distance_to(sq(D.CART)) < 1100:
		var g := Peaks.gust(sq(D.CART))
		if g[0] == "blow" and g[1] > .3 or Skies.flown() and w.t > 4: loosen(sq(D.CART))
	if w.crack >= 0 and w.slide <= 0:
		w.crack += dt
		if w.crack >= D.CRACKS:
			w.slide = .001
			_goes()
	elif w.slide > 0 and w.slide < 1: w.slide = minf(1, w.slide + dt / D.GOES)
	# the shadows
	if not w.seen and _two(): 
		w.seen = true
		if _of("mage", "") == "": say([GaleSecretWords.TWO])


## Where the shadow of whoever stands at p, that high, falls on the cloud; ZERO if there is ground there, or no cloud.
static func shadow(p: Vector2, h: float) -> Vector2:
	if h < GaleSecretData.LOW + .4 or Skies.veil() < .5: return Vector2.ZERO
	var q := p + Vector2(GaleSecretData.LIGHT[0], GaleSecretData.LIGHT[1]) * GaleSecretData.FAR * pow(h - GaleSecretData.LOW, GaleSecretData.MORE) * GaleSecretData.T
	return q if Heights.in_void(w.zone, q) else Vector2.ZERO
static func hers() -> Vector2: return shadow(sq(GaleSecretData.MAGE), 8.0)


## Yours and hers, both on the screen.
static func _two() -> bool:
	var q := hers()
	if q == Vector2.ZERO: return false
	var me := shadow(Run.P.position, Heights.along(w.zone, Run.P.position))
	return me != Vector2.ZERO and me.distance_to(q) > 200 and me.distance_to(q) < 420 and absf(q.y - Run.P.position.y) < 330 and absf(q.x - Run.P.position.x) < 600


# ---------------------------------------------------------------- who says what

static func asks(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Array:
	if not _is(): return []
	var W := GaleSecretWords
	var bye := [{"label": T(KiteWords.BYE), "fn": close}]
	if id == "dagny" and _of("book", false) and int(_of("osk", 0)) < 2:
		return [{"label": T(W.Q_POST), "fn": func():
			var k: int = _d().osk
			_d().osk = 2 if Skies.flown() else k + 1
			Run.dialog_next = Quests._say(n, T(W.DAGNY_RAIN if Skies.flown() else W.DAGNY[k]), bye)
			People.add("dagny", "osk")
			Save.save()
			reopen.call()}]
	if id == "hesper" and _of("carter", false) and not _of("edric", false) and Nest.told():
		return [{"label": T(W.Q_HESPER), "fn": func():
			_d().edric = true
			Run.dialog_next = Quests._say(n, T(W.HESPER), bye)
			People.add("hesper", "edric")
			Save.save()
			reopen.call()}]
	return []


## Odo, before anything else, once you carry them.
static func talk(id: String, n: Dictionary, close: Callable, _reopen: Callable) -> Dictionary:
	if id != "odo" or _of("mirrors", "") != "got" or n.is_empty() or Run.zone == null or Karma.hostile(Run.zone.id): return {}
	return Quests._say(n, _odo(), [{"label": T(KiteWords.BYE), "fn": close}])
static func _odo() -> String:
	_d().mirrors = "given"
	Purse.gain(GaleSecretData.MIRRORS_PAY)
	People.add("odo", "hawks")
	Save.save()
	return T(GaleSecretWords.ODO)


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.erase("gale")
	for c in ["hawks", "carter", "nest"]: Runes._d().chests.erase(c)
	Kite.rehearse(world, "village")
	world.enter_zone(GaleSecretData.ZONE, sq({"post": [44.6, 42.6], "hawks": [89.4, 43.6], "snow": [99.6, 16.4], "two": [28.2, 45.2], "mage": [27.4, 31.0], "lookout": [44.6, 42.6]}[what]))
	if what == "lookout":
		Artifacts.give("spy")
		Run.P.position = post([-.4, .8])


# ---------------------------------------------------------------- drawing

func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _here() -> bool: return on() and Run.P != null and is_same(w.zone, get_parent())
func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _roof, _sea, _words]: n.queue_redraw()


static func _sees(p: Vector2) -> bool: return Run.P.position.distance_to(p) < 1400


func _draw() -> void:
	if not _here(): return
	var D := GaleSecretData
	if _sees(sq(D.POST)):
		AshArt.put(self, "crag/lookout", sq(D.POST), D.POST_TURN)
		_notebook(post(D.BOOK))
		if not Artifacts.has("spy"): ArtifactArt.draw(self, "spy", post(D.GLASS), 34, w.t)
	if _sees(sq(D.HAWK)):
		if _of("mirrors", "") == "": for q in D.MIRRORS: AshArt.put(self, "crag/" + q[2], sq(q), q[3], .62)
		_rope(sq(D.ROPE[0]), sq(D.ROPE[1]))
	if _sees(sq(D.CART)):
		if w.slide > 0 or _of("snow", "") == "down": _cart()
		if _of("snow", "") != "down" or w.slide < 1: _drift()
		if _of("snow", "") == "": _pole()
	if w.slide >= 1 and _sees(sq(D.HEAP)): _heap(sq(D.HEAP))
	if _sees(sq(D.MAGE)):
		AshArt.put(self, "crag/magestone", sq(D.MAGE))
		var k: float = 1.0 if _of("mage", "") == "" else w.brush
		if k > 0: _lump(sq(D.MAGE), k)


## Osk's notebook, shut on the crate, with a very short pencil on it.
func _notebook(p: Vector2) -> void:
	draw_set_transform(p, GaleSecretData.POST_TURN - .25)
	draw_rect(Rect2(-9, -11, 21, 26), Color(0, 0, 0, .3))
	draw_rect(Rect2(-11, -13, 21, 26), Color("#1c1712"))
	draw_rect(Rect2(-9.5, -11.5, 18, 23), Color("#7a3a2c"))
	draw_rect(Rect2(-9.5, -11.5, 4, 23), Color("#5a281e"))
	draw_rect(Rect2(8.5, -10.5, 1.6, 21), Color("#efe4c4"))
	draw_line(Vector2(-2, 4), Vector2(6, -3), Color("#1c1712"), 4.6, true)
	draw_line(Vector2(-2, 4), Vector2(5, -2), Color("#d8a840"), 2.8, true)
	draw_set_transform(Vector2.ZERO)


func _rope(a: Vector2, z: Vector2) -> void:
	Kite._rope(self, a, z, 7 * sin(w.t * 1.3), 4, Color("#c9b088"))
	for p in [a, z]:
		draw_circle(p + Vector2(3, 5), 8, Color(0, 0, 0, .3), true, -1, true)
		draw_circle(p, 8, Color("#241a11"), true, -1, true)
		draw_circle(p, 6, Color("#80613c"), true, -1, true)
		draw_arc(p, 6.5, 0, TAU, 18, Color("#d8c59a"), 2.6, true)


static func _blob(q: Array, off: Vector2, k := 1.0) -> PackedVector2Array:
	var c := Vector2.ZERO
	for p in q: c += sq(p)
	c /= q.size()
	var o := PackedVector2Array()
	for p in q: o.append(c + (sq(p) - c) * k + off)
	o.append(o[0])
	o = NestArt._smooth(o)
	if o[0].distance_to(o[-1]) < 2: o.remove_at(o.size() - 1)
	return o


## The drift: white on top, blue where it overhangs; its cracks before it goes, and it breaks up as it goes over.
func _drift() -> void:
	var s: float = smoothstep(0, 1, w.slide)
	var off := Vector2(330 * s * s, 26 * s)
	var a := 1.0 - smoothstep(.55, 1.0, w.slide)
	var q := _blob(GaleSecretData.SNOW, off + Vector2(8, 12), 1.0 - .2 * s)
	draw_colored_polygon(q, Color(.16, .2, .32, .32 * a))
	q = _blob(GaleSecretData.SNOW, off, 1.0 - .2 * s)
	draw_colored_polygon(q, Color("#c3d6e8", a))
	draw_colored_polygon(_blob(GaleSecretData.SNOW, off + Vector2(-5, -9), .95 - .2 * s), Color("#e6f0f8", a))
	draw_colored_polygon(_blob(GaleSecretData.SNOW, off + Vector2(-14, -20), .74 - .2 * s), Color("#f7fbfe", a))
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 9:
		var p := sq([r.randf_range(98.2, 102.6), r.randf_range(2.4, 11.6)]) + off
		draw_arc(p, r.randf_range(26, 60), .5, 2.1, 14, Color("#b9cee2", .7 * a), 3, true)
	var k: float = clampf(w.crack / GaleSecretData.CRACKS, 0, 1) if w.crack >= 0 else .3 if _of("snow", "") == "loose" else .0
	if k <= 0: return
	for line in [[[97.4, 2.2], [98.6, 4.0], [98.2, 6.2], [99.4, 8.4], [98.9, 10.6], [99.6, 12.6]], [[98.2, 6.2], [100.2, 6.8], [101.6, 6.0], [103.8, 6.8]], [[99.4, 8.4], [101.4, 9.4], [102.8, 9.2]]]:
		var pts := PackedVector2Array()
		for i in line.size(): if i <= ceili(k * (line.size() - 1)): pts.append(sq(line[i]) + off)
		if pts.size() < 2: continue
		draw_polyline(pts, Color("#5f7d9e", a), 3 + 7 * k, true)
		draw_polyline(pts, Color("#2f4560", a), 1.5 + 3 * k, true)


## The post of the old fence, that leans with the weight on it; it stirs as you pull.
func _pole() -> void:
	var p := sq(GaleSecretData.POLE)
	var k: float = w.pull / GaleSecretData.PULL_FOR
	var top := p + Vector2(-14 + 5 * sin(w.t * 40) * minf(1, k * 3), -64 - 20 * k)
	var foot := p + Vector2(4, 6 - 10 * k)
	draw_circle(foot + Vector2(2, 2), 15, Color("#c3d6e8"), true, -1, true)
	draw_line(foot + Vector2(10, 6), top + Vector2(22, 16), Color(0, 0, 0, .18), 11, true)
	draw_line(foot, top, Color("#241a11"), 15, true)
	draw_line(foot, top, Color("#7a5a38"), 10.5, true)
	draw_line(foot + Vector2(-2, 0), top + Vector2(-2, 0), Color("#a88456"), 3.5, true)
	for u in [.35, .75]: draw_line(foot.lerp(top, u) + Vector2(-9, -3), foot.lerp(top, u) + Vector2(9, 1), Color("#5c6066"), 4, true)


## What was under it: a cart with ice on its boards, and a man on the ground by its shafts with snow on his shoulders.
func _cart() -> void:
	var p := sq(GaleSecretData.CART)
	draw_set_transform(p, .12)
	draw_rect(Rect2(-40, -62, 92, 118), Color(0, 0, 0, .28))
	for s in [-1, 1]:
		draw_rect(Rect2(s * 48 - 8, -46, 16, 44), Color("#1c1712"))
		draw_rect(Rect2(s * 48 - 5.5, -43, 11, 38), Color("#6b5236"))
		draw_line(Vector2(s * 26, 52), Vector2(s * 20, 128), Color("#1c1712"), 10, true)
		draw_line(Vector2(s * 26, 52), Vector2(s * 20, 128), Color("#7a5f40"), 6, true)
	draw_rect(Rect2(-42, -66, 84, 122), Color("#1c1712"))
	for i in 6: draw_rect(Rect2(-39 + i * 13, -63, 12, 116), Color("#80674a").lightened(.07 * (i % 3)))
	draw_rect(Rect2(-42, -66, 84, 8), Color("#54412c"))
	draw_rect(Rect2(-42, 48, 84, 8), Color("#54412c"))
	# the mark of what it carried: a ring of rust as long as an anchor's shank
	draw_arc(Vector2(-4, -8), 26, 0, TAU, 30, Color("#8a4a28", .55), 6, true)
	draw_line(Vector2(-4, 18), Vector2(-4, 44), Color("#8a4a28", .45), 7, true)
	for q in [[-24, -44, 15], [20, 30, 19], [28, -50, 10], [-30, 36, 12]]: draw_circle(Vector2(q[0], q[1]), q[2], Color("#e6f0f8", .92), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	p = sq(GaleSecretData.CARTER) + Vector2(4, 8)
	draw_circle(p + Vector2(4, 6), 24, Color(0, 0, 0, .26), true, -1, true)
	for s in [-1, 1]:
		draw_line(p + Vector2(s * 9, 6), p + Vector2(s * 11, 30), Color("#1c1712"), 14, true)
		draw_line(p + Vector2(s * 9, 6), p + Vector2(s * 11, 29), Color("#4d5663"), 10, true)
		draw_line(p + Vector2(s * 19, 0), p + Vector2(s * 9, 21), Color("#1c1712"), 11, true)
		draw_line(p + Vector2(s * 19, 0), p + Vector2(s * 9, 20), Color("#75604a"), 7.4, true)
	draw_circle(p, 0.1, Color.WHITE)
	draw_set_transform(p, 0, Vector2(1.35, .8))
	draw_circle(Vector2.ZERO, 18, Color("#1c1712"), true, -1, true)
	draw_circle(Vector2.ZERO, 16, Color("#75604a"), true, -1, true)
	draw_circle(Vector2(-3, -5), 12, Color("#e6f0f8"), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	draw_circle(p + Vector2(0, 2), 11.5, Color("#1c1712"), true, -1, true)
	draw_circle(p + Vector2(0, 2), 9.6, Color("#5a4836"), true, -1, true)
	draw_circle(p + Vector2(-2, -1), 7, Color("#f2f7fb"), true, -1, true)
	if not _of("carter", false):
		draw_set_transform(p + Vector2(9, 21), .4)
		draw_rect(Rect2(-6, -5, 13, 10), Color("#1c1712"))
		draw_rect(Rect2(-5, -4, 11, 8), Color("#efe4c4"))
		draw_set_transform(Vector2.ZERO)


func _heap(p: Vector2) -> void:
	for q in [[0, 0, 62], [-44, 26, 44], [46, 22, 40], [10, 44, 46], [-20, -34, 38]]: draw_circle(p + Vector2(q[0] + 5, q[1] + 8), q[2], Color(.16, .2, .32, .2), true, -1, true)
	for q in [[0, 0, 62], [-44, 26, 44], [46, 22, 40], [10, 44, 46], [-20, -34, 38]]: draw_circle(p + Vector2(q[0], q[1]), q[2], Color("#c9daea"), true, -1, true)
	for q in [[-6, -8, 50], [-48, 20, 33], [42, 16, 30], [6, 36, 34], [-24, -40, 27]]: draw_circle(p + Vector2(q[0], q[1]), q[2], Color("#f2f8fc"), true, -1, true)


## Forty winters of snow on her: only a shoulder's shape, and the tips of some fingers.
func _lump(p: Vector2, k: float) -> void:
	for q in [[5, 9, 1.05, "#8ea7c0"], [0, 0, 1.03, "#c6d8e8"], [-2, -4, .9, "#e4eef6"], [-5, -9, .66, "#f8fbfe"]]:
		var o := PackedVector2Array()
		for u in [[-50, -46], [-8, -56], [44, -50], [58, -10], [52, 42], [14, 56], [-40, 52], [-60, 8], [-50, -46]]: o.append(p + Vector2(q[0], q[1] + 26 * (1 - k)) + Vector2(u[0], u[1]) * q[2] * (.55 + .45 * k))
		var s := NestArt._smooth(o)
		if s[0].distance_to(s[-1]) < 2: s.remove_at(s.size() - 1)
		draw_colored_polygon(s, Color(Color(q[3]), k * (.4 if q[2] == 1.05 else 1.0)))
	for q in [[-16, -14, 20, "#ffffff"], [16, -12, 13, "#ffffff"]]:
		draw_circle(p + Vector2(q[0], q[1]) + Vector2(0, 26 * (1 - k)), q[2] * (.55 + .45 * k), Color(Color(q[3]), k * (.45 if q[2] == 50 else 1.0)), true, -1, true)
	for i in 3: draw_line(p + Vector2(-20 + i * 6, 30), p + Vector2(-21 + i * 6.5, 40), Color("#8d938f", k), 4.6, true)


func _draw_roof() -> void:
	if not _here() or w.roof <= 0 or not _sees(sq(GaleSecretData.POST)): return
	AshArt.put(_roof, "crag/lookoutroof", sq(GaleSecretData.POST), GaleSecretData.POST_TURN, 1.0, Color(1, 1, 1, w.roof))
	# (half under this winter's snow)
	for q in [[-1.1, -1.25, .5], [-.4, -1.3, .62], [.4, -1.28, .55], [1.05, -1.22, .5], [.1, -.8, .4], [-.75, -.75, .32]]:
		_roof.draw_circle(post([q[0], q[1]]), q[2] * GaleSecretData.T, Color(.94, .97, .99, w.roof), true, -1, true)


## Whoever stands over the cloud with the light behind throws a huge shadow on it, with a ring of colours round the head.
func _draw_sea() -> void:
	if not _here() or Skies.veil() < .5: return
	var a := clampf((Peaks.w.h - 6.2) * 1.6, 0, 1) if Peaks.on() else 0.0
	if a <= 0: return
	var me := shadow(Run.P.position, maxf(Peaks.w.h, 6.0))
	if me != Vector2.ZERO and Run.P.drop.is_empty() and Run.P.hop.is_empty() and not Sled.busy(): _giant(me, Run.P.move * 8 + Vector2(sin(w.t * 1.1) * 3, 0), a, false)
	var q := hers()
	if q != Vector2.ZERO and _sees(q): _giant(q, Vector2.ZERO, a, true)


func _giant(p: Vector2, lean: Vector2, a: float, sits: bool) -> void:
	var c := Color(.16, .22, .38, .40 * a)
	var u := Vector2(GaleSecretData.LIGHT[0], GaleSecretData.LIGHT[1])
	var n := u.orthogonal()
	var head := p + lean
	var s := 1.0
	# the body, stretched away from the light; hers is broad and low, with a bench
	var body := PackedVector2Array()
	for q in ([[-18, -6], [-46, -34], [-62, -70], [-104, -92], [-104, -132], [92, -132], [92, -92], [58, -70], [44, -34], [18, -6]] if sits else [[-16, -4], [-44, -26], [-52, -92], [-40, -168], [40, -168], [52, -92], [44, -26], [16, -4]]): body.append(p + n * q[0] * s + u * q[1] * s)
	var soft := NestArt._smooth(body)
	_sea.draw_colored_polygon(soft, c)
	_sea.draw_circle(head + u * 14, 34, c, true, -1, true)
	for i in 5: _sea.draw_arc(head + u * 14, 74 + i * 11, 0, TAU, 48, Color(["#7f9be0", "#7fd0c8", "#a8dc8a", "#f2dc7a", "#ee9070"][i], .42 * a), 12, true)
	_sea.draw_circle(head + u * 14, 118, Color(1, 1, 1, .10 * a), true, -1, true)


func _draw_words() -> void:
	if not _here() or Run.quiet: return
	if not w.say.is_empty(): TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), T(w.say[0]), minf(1, w.say_t * 5))
	elif Run.talk_to.begins_with("gale:"):
		var k := Run.talk_to.get_slice(":", 1)
		Look.wtext(_words, Look.BODY, 14, T(GaleSecretWords.P[k]).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

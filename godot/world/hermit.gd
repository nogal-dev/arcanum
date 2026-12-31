class_name Hermit
## "What grows down there" (v0.130, docs/zona-marisma-misiones.md §6; places and numbers in HermitData, words in HermitWords, how it
## looks in HermitArt): the sea cave under the witch's hill, its own small tide, and the hermit crab at the end of it, that wears half
## a ship. You kill it, bring it the other half, or leave it be: and then, the night of the great tide, it takes a house.
##
## Save.d.hermit: state "" / "asked" / "prow" (the old shell is there to look into) / "done"; end "dead", "moved"; worn: "prow" or "house";
## met; warned: Halla told you; hull: where the hull is, if you have moved it [x, y, degrees] in squares.

## Outside: {world, zone, hull: {p, ang, up}, body, tow, scene: {t, ...}, breath}. Inside: {in, t, clock, was, him: {e, mode, t, face, ...}, little, breath}
static var w := {}
static var _full = null
static var _said := -9.0

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * HermitData.T
static func _d() -> Dictionary:
	var d = Save.d.get("hermit")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.hermit = {}
	Save.d.hermit.merge({"state": "", "end": "", "worn": "prow", "met": false, "warned": false, "hull": [], "seen": false})
	_full = Save.d.hermit
	return Save.d.hermit
static func _is() -> bool: return Save.d.get("hermit") is Dictionary
static func state() -> String: return Save.d.hermit.get("state", "") if _is() else ""
static func end() -> String: return Save.d.hermit.get("end", "") if _is() else ""
static func worn() -> String: return Save.d.hermit.get("worn", "prow") if _is() else "prow"
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func inside() -> bool: return on() and w.has("in")
static func towing() -> bool: return on() and w.get("tow", false)
static func alive() -> bool: return end() == ""


# ---------------------------------------------------------------- laying it out

## Before the zone is built: the house it took has no walls any more.
static func on_map(map: Dictionary) -> void:
	if String(map.get("name", "")) != HermitData.ZONE: return
	if _takes(): _d().worn = "house"
	if worn() == "house": map.turned = map.turned.filter(func(t): return Vector2(t[0], t[1]).distance_to(sq(HermitData.TAKEN)) > 60)


## The great tide has come and gone, and nobody had seen to it.
static func _takes() -> bool: return worn() == "prow" and alive() and Surge.state() == "done"


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id == HermitData.CAVE: _lay_cave(world, zone)
	elif zone.id == HermitData.ZONE:
		var q := hull_at()
		w = {"world": world, "zone": zone, "t": 0.0, "tow": false, "hull": {"p": sq(q), "ang": deg_to_rad(q[2])} if end() != "moved" else {}, "body": null, "breath": 0.0, "scene": {}, "deck": 40.0}
		_solid()
		if worn() == "house" and not _d().seen: w.tell = 6.0
	if on(): HermitArt.lay(zone)


static func hull_at() -> Array:
	if _is() and not Save.d.hermit.get("hull", []).is_empty(): return Save.d.hermit.hull
	return HermitData.HULL_AFTER if Surge.state() in ["tell", "done"] or Save.d.seals.has("tides") else HermitData.HULL


## You walk round it where it lies; afloat, boats do too.
static func _solid() -> void:
	if w.body != null: w.body.queue_free()
	w.body = null
	if w.hull.is_empty() or w.tow: return
	w.body = Quarry._solid(w.zone, w.hull.p, w.hull.ang, Vector2(2.9, 7.6) * HermitData.T)
static func bars(p: Vector2) -> bool:
	if not on() or w.has("in") or w.hull.is_empty() or w.tow: return false
	if p.distance_squared_to(w.hull.p) > 90000: return false
	var q: Vector2 = (p - w.hull.p).rotated(-w.hull.ang)
	return absf(q.x) < 92 and absf(q.y) < 206


static func begin(from := "") -> void:
	if state() != "": return
	_d().state = "asked"
	Commission.start(HermitData.QUEST)
	if from != "": People.add(from, "hermit")
	Save.save()


static func now() -> String:
	var S: Dictionary = HermitWords.STEPS
	if state() == "prow": return S.prow
	if towing(): return S.tow
	return S.him if _d().met else S.find


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on(): return ""
	if w.has("in"): return "hermit:prow" if state() == "prow" and end() == "dead" and p.distance_to(w.lies) < 130 else ""
	if not w.scene.is_empty(): return ""
	if state() == "prow" and end() == "moved" and p.distance_to(sq(HermitData.PROW)) < 120: return "hermit:prow"
	if Tide.aboard():
		if w.tow: return "hermit:leave" if p.distance_to(sq(HermitData.LAND)) < HermitData.LANDS else "hermit:loose"
		return "hermit:rope" if not w.hull.is_empty() and p.distance_to(w.hull.p) < HermitData.REACH + 60 and alive() and _knows() else ""
	if p.distance_to(sq(HermitData.MOUTH)) < HermitData.BY_MOUTH: return "hermit:in"
	return "hermit:hull" if not w.hull.is_empty() and alive() and p.distance_to(w.hull.p) < HermitData.REACH else ""
static func _knows() -> bool: return _d().met or _d().warned
static func prompt(what: String) -> String:
	return {"in": HermitWords.P_IN, "rope": HermitWords.P_ROPE, "loose": HermitWords.P_LOOSE, "leave": HermitWords.P_LEAVE, "prow": HermitWords.P_ROOF if worn() == "house" else HermitWords.P_PROW, "hull": HermitWords.P_HULL}[what.substr(7)]


static func use(what: String) -> void:
	match what:
		"hermit:in":
			if Tide.level() > .3: return Run.toast(T(HermitWords.SHUT_MOUTH), Color("#9fd0ff"))
			begin()
			w.world.enter_zone(HermitData.CAVE, sq(HermitData.SPAWN))
		"hermit:hull":
			Run.toast(T(HermitWords.HULL_LOOK), Color("#e8dcc0"))
			if _knows(): Run.toast(T(HermitWords.HULL_KNOW), Color("#e8c878"))
		"hermit:rope":
			if not _floats(w.hull.p) and Tide.level() < HermitData.FLOATS: return Run.toast(T(HermitWords.HULL_DRY), Color("#c99a66"))
			begin()
			w.tow = true
			_solid()
			Sound.play("creak", w.hull.p, 4, .5)
			Run.toast(T(HermitWords.HULL_TIED), Color("#e8c878"))
		"hermit:loose": _loose()
		"hermit:leave": _deliver()
		"hermit:prow": _look_in()


static func _loose() -> void:
	w.tow = false
	Sound.play("latch", w.hull.p, -4, .8)
	_d().hull = [w.hull.p.x / HermitData.T, w.hull.p.y / HermitData.T, rad_to_deg(w.hull.ang)]
	_solid()
	Save.save()


## (Creatures, spells) Rowing with it behind there is no magic.
static func hands() -> bool:
	if not towing(): return false
	if Run.time - _said > 1.5:
		_said = Run.time
		Run.txt(Run.P.x, Run.P.y - 60, T(HermitWords.HULL_HANDS), "#b9b3dc")
	return true


static func _floats(p: Vector2) -> bool: return Tide.floats(p, Tide.level())


## It follows on its rope, stern first; off the sand it slides, once the water is high enough to let go of it.
static func _tow(dt: float) -> void:
	if not Tide.aboard(): return _loose()
	var b: Dictionary = Tide.w.boats[Tide.w.on]
	var H: Dictionary = w.hull
	var d: Vector2 = H.p - b.p
	if d.length() <= HermitData.ROPE: return
	var go: Vector2 = b.p + d.normalized() * HermitData.ROPE - H.p
	var beached: bool = not _floats(H.p) and Tide.level() >= HermitData.FLOATS
	var went := false
	for a: float in [0.0, .5, -.5, 1.0, -1.0, 1.4, -1.4]:
		var n: Vector2 = H.p + go.rotated(a) * cos(a)
		if not beached and not _floats(n): continue
		H.p = n
		went = true
		break
	H.ang = lerp_angle(H.ang, (b.p - H.p).angle() + PI / 2, minf(1, dt * 1.1))
	if went and H.p.distance_to(b.p) <= HermitData.ROPE + 40: return
	var held: Vector2 = H.p + (b.p - H.p).normalized() * (HermitData.ROPE + 4)
	if _floats(held):
		b.p = held
		Run.P.position = held
	b.v *= .6
	if not went and Run.time - w.get("told", -9.0) > 6:
		w.told = Run.time
		Run.toast(T(HermitWords.HULL_STOP), Color("#c99a66"))


# ---------------------------------------------------------------- it moves house

static func _deliver() -> void:
	w.tow = false
	w.scene = {"t": 0.0, "p": sq(HermitData.MOUTH), "said": 0, "hull": w.hull.p, "ang": w.hull.ang}
	Run.toast(T(HermitWords.LEFT), Color("#e8dcc0"))
	Sound.play("latch", w.hull.p)


## Out of the cave with the old one on, a good look at the new one, across with nothing on, and away.
static func _moving(dt: float) -> void:
	var s: Dictionary = w.scene
	var was: float = s.t
	s.t += dt
	var at := func(t: float) -> bool: return was < t and s.t >= t
	Run.P.iframes = maxf(Run.P.iframes, .3)
	var prow := sq(HermitData.PROW)
	if at.call(1.6): Sound.play("groan", s.p, 2, .8)
	if s.t < 5: s.p = sq(HermitData.MOUTH).lerp(prow, smoothstep(1.4, 4.6, s.t))
	if at.call(5.2): Run.toast(T(HermitWords.TRIES), Color("#e8c878"))
	if s.t >= 5 and s.t < 8.4: s.p = prow.lerp(s.hull + (prow - s.hull).normalized() * 150, smoothstep(5.2, 8.0, s.t))
	if at.call(9.0): Run.toast(T(HermitWords.MOVES), Color("#e8c878"))
	if s.t >= 9 and s.t < 11.4: s.p = (s.hull + (prow - s.hull).normalized() * 150).lerp(s.hull, smoothstep(9.0, 11.0, s.t))
	if at.call(11.0):
		Sound.play("creak", s.hull, 6, .5)
		Run.ring(s.hull.x, s.hull.y, 170, Color("#cfe8ee"), .9)
	if at.call(12.6): Run.toast(T(HermitWords.GOES), Color("#bfe4ff"))
	if s.t >= 12:
		var out := sq(HermitData.OUT)
		w.hull.p = s.hull.lerp(out, smoothstep(12.0, 21.0, s.t))
		w.hull.ang = lerp_angle(w.hull.ang, (out - s.hull).angle() + PI / 2, minf(1, dt * .9))
		s.p = w.hull.p
	if s.t < 21: return
	var d := _d()
	d.state = "prow"
	d.end = "moved"
	w.scene = {}
	w.hull = {}
	Karma.shift(3)
	Save.save()


## What is in its old shell, whichever it was.
static func _look_in() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[HermitData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != HermitData.QUEST)
	Run.toast(T(HermitWords.ROOF if worn() == "house" else HermitWords.PROW), Color("#e8dcc0"))
	Artifacts.give("shell")
	Rules.gain_char_xp(HermitData.XP)
	if Witch.end() == "trust": People.add("halla", "hermit_" + d.end)
	Sound.play("learn")
	Save.save()


# ---------------------------------------------------------------- the cave

static func _lay_cave(world: GameWorld, zone: Zone) -> void:
	w = {"in": true, "world": world, "zone": zone, "t": 0.0, "clock": 0.0, "was": 0.0, "breath": 2.0, "him": {}, "little": [], "safe": sq(HermitData.DRY), "sink": 0.0, "lies": sq(HermitData.HALL)}
	for q in HermitData.LITTLE: w.little.append({"what": q[0], "p": sq([q[1], q[2]]), "home": sq([q[1], q[2]]), "a": randf() * TAU, "go": Vector2.ZERO, "t": randf() * 2, "hid": 0.0})
	if state() == "": begin()
	if not alive(): return
	var e := Enemy.make("hermit", sq(HermitData.HALL), HermitData.LEVEL)
	world.add_creature(e)
	w.him = {"e": e, "mode": "sits", "t": 0.0, "face": PI / 2, "to": Vector2.ZERO, "from": Vector2.ZERO, "walk": 0.0, "clang": -9.0, "hurt": 0.0}


## How high the ground is: the pools, the ledge under the hole, the climb to the hall.
static func ground(p: Vector2) -> float:
	var H := HermitData
	var q := p / H.T
	var g := H.FLOOR
	for c in H.POOLS: g = lerpf(H.POOL, g, smoothstep(.62, 1.0, q.distance_to(Vector2(c[0], c[1])) / c[2]))
	g = lerpf(H.LEDGE, g, smoothstep(.8, 1.35, q.distance_to(Vector2(H.HOLE[0], H.HOLE[1])) / 3.2))
	return lerpf(g, H.TOP, smoothstep(H.SLOPE[0], H.SLOPE[1], q.y))
static func level() -> float:
	var q: Dictionary = HermitData.TIDE
	var t: float = fmod(w.get("clock", 0.0), q.low + q.rise + q.high + q.fall)
	if t < q.low: return HermitData.LOW
	t -= q.low
	if t < q.rise: return lerpf(HermitData.LOW, HermitData.HIGH, smoothstep(0, 1, t / q.rise))
	t -= q.rise
	if t < q.high: return HermitData.HIGH
	return lerpf(HermitData.HIGH, HermitData.LOW, smoothstep(0, 1, (t - q.high) / q.fall))
static func depth(p: Vector2) -> float: return maxf(0, level() - ground(p)) if inside() else 0.0


static func holds(_ex: Dictionary) -> String: return HermitWords.SHUT_IN if inside() and level() > .45 else ""


static func lights() -> Array:
	var out := [[Run.P.position, Run.P.position, 400.0, -1.0]]
	for q in HermitData.GLOWS: out.append([sq(q), sq(q), 120.0, -.55])
	out.append([sq(HermitData.HOLE), sq(HermitData.HOLE), 230.0, -1.0])
	out.append([sq([18.6, 53]), sq([18.6, 53]), 260.0 * clampf(1.4 - level() * 1.6, .1, 1), -1.0])
	for k in w.little: if k.what == "lantern": out.append([k.p, k.p, 130.0, .9])
	if not w.him.is_empty() and is_instance_valid(w.him.e): out.append([w.him.e.position, w.him.e.position, 300.0, -.6])
	return out + Hearth.lights()


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.has("in"): return _cave(dt)
	if w.has("tell"):
		w.tell -= dt
		if w.tell <= 0:
			w.erase("tell")
			_d().seen = true
			Run.toast(T(HermitWords.WALKS), Color("#ff9a7a"))
	if w.tow: _tow(dt)
	if not w.scene.is_empty(): return _moving(dt)
	# the hill breathes while the mouth is under
	if Tide.level() > .3:
		w.breath -= dt
		if w.breath <= 0:
			w.breath = HermitData.BREATH
			w.puff = w.t
			if Run.P.position.distance_to(sq(HermitData.BLOW)) < 900:
				Sound.play("dash", sq(HermitData.BLOW), 2, .45)
				if state() == "" and not w.has("heard") and Run.P.position.distance_to(sq(HermitData.BLOW)) < 380:
					w.heard = true
					begin()
					Run.toast(T(HermitWords.BREATH_SEEN), Color("#bfe4ff"))
	# and once it has gone, it can be seen going by from up there
	if end() == "moved":
		w.deck -= dt
		if w.deck < 0 and Run.P.position.distance_to(sq(HermitData.LOOKOUT)) < 260:
			w.deck = 240.0
			w.passes = 0.0
			Run.toast(T(HermitWords.PASSES), Color("#bfe4ff"))
		if w.has("passes"):
			w.passes += dt / 34.0
			if w.passes > 1: w.erase("passes")


static func _cave(dt: float) -> void:
	var P := Run.P
	var before := level()
	w.clock += dt
	var now := level()
	if before <= HermitData.LOW and now > HermitData.LOW:
		Run.toast(T(HermitWords.RISES), Color("#bfe4ff"))
		Sound.play("hit_water", sq([18.6, 52]), 0, .5)
	var d := depth(P.position)
	if d > .03: P.st.water = maxf(P.st.water, .5)
	w.sink = w.sink + dt if d > HermitData.DEEP else 0.0
	if w.sink > .5:
		w.sink = 0.0
		P.hp = maxf(1, P.hp - P.max * HermitData.SWEPT)
		P.position = w.safe
		P.slide = Vector2.ZERO
		P.iframes = maxf(P.iframes, 1.0)
		Run.fade = maxf(Run.fade, .9)
		Sound.play("hit_water", P.position)
		Run.toast(T(HermitWords.INWARD), Color("#9fd0ff"))
	w.breath -= dt
	if w.breath <= 0:
		w.breath = HermitData.BREATH
		if now > .6:
			w.puff = w.t
			Sound.play("dash", sq(HermitData.HOLE), 3, .45)
			if P.position.distance_to(sq(HermitData.HOLE)) < HermitData.UNDER:
				w.world.enter_zone(HermitData.ZONE, sq(HermitData.BLOW_YOU))
				Run.fade = 1.2
				Run.ring(Run.P.x, Run.P.y, 90, Color("#e8f6ff"), .8)
				return Run.toast(T(HermitWords.UP), Color("#bfe4ff"))
	for k in w.little: _scuttle(k, dt)
	if not w.him.is_empty(): _him(dt)


## They want nothing to do with you: they go away sideways, and shut themselves in if you get close.
static func _scuttle(k: Dictionary, dt: float) -> void:
	var far: float = k.p.distance_to(Run.P.position)
	k.hid = move_toward(k.hid, 1.0 if far < 84 else 0.0, dt * (5 if far < 84 else .8))
	k.t -= dt
	if k.t <= 0:
		k.t = randf_range(.7, 2.6)
		k.go = Vector2.ZERO if randf() < .45 else Vector2.from_angle(randf() * TAU) * 26
		if k.p.distance_to(k.home) > 110: k.go = k.p.direction_to(k.home) * 30
	if far < 200 and far > 84: k.go = Run.P.position.direction_to(k.p).rotated(.5) * 74
	if k.hid > .2 or k.go == Vector2.ZERO: return
	var n: Vector2 = k.p + k.go * dt
	if w.zone.bad_step(n, 13) or n.y < 19 * 48 and k.home.y > 21 * 48:
		k.go = -k.go.rotated(.7)
		return
	k.p = n
	k.a = lerp_angle(k.a, k.go.angle() + PI / 2, minf(1, dt * 6))


# ---------------------------------------------------------------- him

static func is_it(e: Body) -> bool: return inside() and not w.him.is_empty() and is_instance_valid(w.him.e) and is_same(w.him.e, e)
## (Combat) Your magic from in front of him only meets what he wears: true if that is all it does.
static func struck(e: Enemy, from: Vector2) -> bool:
	if not is_it(e): return false
	var k: Dictionary = w.him
	if k.mode == "sits": _wakes()
	if k.mode == "stuck": return false
	if absf(angle_difference(k.face, (from - e.position).angle())) > HermitData.FRONT: return false
	if Run.time - k.clang > .5:
		k.clang = Run.time
		Sound.play("hit_steel", e.position, -2, .5)
		Run.ring(e.x, e.y, 60, Color("#c8a878"), .25)
		if not k.has("told"):
			k.told = true
			Run.toast(T(HermitWords.CLANG_HOUSE if worn() == "house" else HermitWords.CLANG), Color("#e8d9c0"))
	return true


static func _wakes() -> void:
	var k: Dictionary = w.him
	k.mode = "rests"
	k.t = 1.2
	k.e.aggro = true
	if not _d().met:
		_d().met = true
		Save.save()
	Sound.play("groan", k.e.position, 4, .55)
	Run.toast(T(HermitWords.MEETS_HOUSE if worn() == "house" else HermitWords.MEETS), Color("#ffcf9a"))


## In his hall only: he shuffles round to keep the prow between you and him, aims, charges, and the rock holds him by it for a while.
static func _him(dt: float) -> void:
	var H := HermitData
	var k: Dictionary = w.him
	if not is_instance_valid(k.e) or k.e.hp <= 0: return _dies()
	var e: Enemy = k.e
	w.last = e.position
	var P := Run.P
	var mid := sq(H.HALL)
	var here := P.position.distance_to(mid) < (H.HALL_R + 1.6) * H.T
	e.kx = 0.0
	e.ky = 0.0
	k.t -= dt
	k.hurt = maxf(0, k.hurt - dt)
	if e.hp < k.get("hp", e.hp): k.hurt = .2
	k.hp = e.hp
	var to := P.position - e.position
	match k.mode:
		"sits": if here and to.length() < H.SEES: _wakes()
		"rests":
			k.face = rotate_toward(k.face, to.angle(), H.TURN * dt)
			if not here:      # (he doesn't leave his hall: he goes back to its middle, and gets his breath back)
				_step(mid, 60 * dt)
				e.hp = minf(e.max, e.hp + e.max * .02 * dt)
				return
			if to.length() > 210: _step(P.position, 58 * dt)
			if k.t > 0: return
			if to.length() < H.SNAP_R:
				k.mode = "snaps"
				k.t = H.SNAP
				Run.TE.append({"kind": "ring", "x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": H.SNAP_R, "w": 0.0, "t": H.SNAP, "total": H.SNAP, "el": "", "form": "strike", "dmg": e.dmg, "who": "hermit"})
				return
			if absf(angle_difference(k.face, to.angle())) > .3 and k.t > -1.4: return      # (nobody dances round him for ever)
			k.mode = "aims"
			k.t = H.AIMS
			k.face = to.angle()
			k.from = e.position
			k.to = _until_rock(e.position, k.face)
			Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": k.to.x + cos(k.face) * 90, "y2": k.to.y + sin(k.face) * 90, "r": 0.0, "w": H.WIDE, "t": H.AIMS, "total": H.AIMS, "el": "", "form": "strike", "dmg": 0.0, "who": "hermit"})
			Sound.play("creak", e.position, 2, .6)
		"snaps": if k.t <= 0: _rest()
		"aims": if k.t <= 0:
			k.mode = "rushes"
			k.hit = false
			Sound.play("dash", e.position, 4, .5)
		"rushes":
			e.position = e.position.move_toward(k.to, H.RUSH * dt)
			if not k.hit and P.position.distance_to(e.position + Vector2.from_angle(k.face) * 60) < H.WIDE + P.r + 14:
				k.hit = true
				Combat.hit_player(e.dmg * 1.5, "", "strike", {"x": e.x, "y": e.y, "who": "hermit"})
			if e.position.distance_to(k.to) > 2: return
			if k.rock:
				k.mode = "stuck"
				k.t = H.STUCK
				Run.shake = maxf(Run.shake, .5)
				Sound.play("hit_earth", e.position, 5, .6)
				if not k.has("told2"):
					k.told2 = true
					Run.toast(T(HermitWords.STUCK), Color("#ffd76a"))
			else: _rest()
		"stuck": if k.t <= 0:
			_rest()
			_step(mid, 40)
			Sound.play("creak", e.position, 0, .8)


static func _rest() -> void:
	w.him.mode = "rests"
	w.him.t = randf_range(HermitData.RESTS[0], HermitData.RESTS[1]) * (.65 if w.him.e.hp < w.him.e.max * .4 else 1.0)


static func _step(p: Vector2, by: float) -> void:
	var e: Enemy = w.him.e
	var n := e.position.move_toward(p, by)
	if n.distance_to(sq(HermitData.HALL)) > (HermitData.HALL_R - .6) * HermitData.T: return
	w.him.walk += e.position.distance_to(n)
	e.position = n


## Straight on until the rock (or as far as he can run). He stops with the prow in it, not his body.
static func _until_rock(p: Vector2, a: float) -> Vector2:
	var u := Vector2.from_angle(a)
	w.him.rock = false
	for s in range(0, int(HermitData.LONG), 8):
		var q := p + u * s
		if w.zone.bad_step(q + u * 92, 10):
			w.him.rock = true
			return q
		if q.y > 17.6 * HermitData.T: return q
	return p + u * HermitData.LONG


static func _dies() -> void:
	var d := _d()
	w.lies = w.get("last", sq(HermitData.HALL))
	w.face = w.him.face
	if is_instance_valid(w.him.e): w.him.e.visible = false      # (what is left of him is drawn by HermitArt)
	w.him = {}
	d.state = "prow"
	d.end = "dead"
	Run.toast(T(HermitWords.DIES), Color("#e8dcc0"))
	Save.save()


# ---------------------------------------------------------------- who says what

static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not on() or w.has("in"): return {}
	var W := HermitWords
	var d := _d()
	var bye := [{"label": T(W.BYE), "fn": close}]
	if id == "halla" and Witch.end() == "trust" and Witch.state() == "done":
		if alive() and worn() == "prow" and not d.warned:
			d.warned = true
			begin("halla")
			return Quests._say(n, T(W.H_WARN), [{"label": T(W.Q_AND), "fn": func():
				Run.dialog_next = Quests._say(n, T(W.H_THEN), [{"label": T(W.Q_SEE), "fn": close}])
				reopen.call()}])
		var line: String = W.H_HOUSE if worn() == "house" and alive() else W.H_SIZE if alive() else W.H_MOVED if d.end == "moved" else W.H_DEAD
		if d.get("halla", "") != line:
			d.halla = line
			return Quests._say(n, T(line), bye)
	if ReedNight.mode() != "" or Beacon.mode() != "": return {}
	var what: String = "house" if worn() == "house" and alive() else d.end
	var L: Array = W.A.get(what, {}).get(id, [])
	return Quests._say(n, T(L[0]), bye) if not L.is_empty() and Run.rand() < .4 else {}


# ---------------------------------------------------------------- the shell

## Is there something here you haven't found? (Only what you could find now.)
static func secret_in(zone_id: String) -> bool:
	for c in Chests.all():
		if c.id in ["hawks", "nest"] and Nest.chain() == "sold": continue      # (no wind will take you there now)
		if c.get("zone", "") == zone_id and not Chests.opened(c.id) and Rumours.holds(c.get("when", "")): return true
	match zone_id:
		"quarry":
			var h: Dictionary = Save.d.get("hill", {}) if Save.d.get("hill") is Dictionary else {}
			var ring: bool = Sill.broken() or h.get("home", false) and Artifacts.has("plumb")      # (one of them gone: it never opens)
			return not (ring and h.get("split", false) and h.get("chest", false))
		"marsh": return ReedNight.state() == "done" and ReedNight._d().lowen == ""
		"crag": return GaleSecrets.hidden()
		"rime": return RimeSecrets.hidden()
		"cinder": return Smoke.hidden() or AshSecrets.hidden()
	return false


static func murmur(zone: Zone) -> void:
	if not Artifacts.worn("shell") or not secret_in(zone.id): return
	Artifacts.sea()
	Sound.play("canary", null, -14, .4)
	Run.toast(T(HermitWords.MURMURS), Color("#e8c8b0"))


# ---------------------------------------------------------------- the panel

static func rehearse(world: GameWorld, what: String) -> void:
	Surge.rehearse(world, "window")
	Save.d.hermit = {}
	Save.d.quests.erase(HermitData.QUEST)
	if Save.d.get("artifacts") is Dictionary:
		Save.d.artifacts.have.erase("shell")
		Save.d.artifacts.worn.erase("shell")
	var d := _d()
	if what in ["house", "gone"]:
		Save.d.surge = {"state": "done", "halla": "saved", "houses": 0, "gaps": 0, "drowned": []}
		d.worn = "house"
	if what == "halla": return world.enter_zone(HermitData.ZONE, Settle.spot(WitchData.ZONE, WitchData.HOUSE, 3.4, 4.2))
	if what == "blow":
		world.enter_zone(HermitData.ZONE, sq([85.6, 171.0]))
		return Tide.set_high(true)
	if what == "gone": return world.enter_zone(HermitData.ZONE, sq([97.0, 66.0]))
	Commission.start(HermitData.QUEST)
	d.state = "asked"
	d.met = what in ["hull", "tow"]
	match what:
		"mouth": world.enter_zone(HermitData.ZONE, sq(HermitData.LEDGE_YOU))
		"him", "house": world.enter_zone(HermitData.CAVE, sq([18, 19.4]))
		"flood":
			world.enter_zone(HermitData.CAVE, sq([15, 30]))
			w.clock = HermitData.TIDE.low - 3
		"hull", "tow":
			world.enter_zone(HermitData.ZONE, sq([155.6, 160.8]))
			Tide.set_high(true)
			Tide.w.boats[0].p = sq([156.6, 163.6])
			if what == "tow":
				Tide.w.on = 0
				Run.P.position = Tide.w.boats[0].p
				use("hermit:rope")

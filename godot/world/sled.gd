class_name Sled
extends Node2D
## Wren's sled (v0.148, docs/zona-stormcrag-misiones.md; numbers in SledData, words in SledWords). You go down the frozen gully sitting, from the
## high snow to the meadow: you lean, brake and jump, and there are rocks, ridges of hard snow and gusts from the side. Two races against her,
## the second for the one that counts; then she doesn't speak to you for a while, and then the sled is yours. To go up, Brill's basket.
##
## Save.d.sled: state "" / "asked" / "first" (beaten once) / "sulk" / "done" / "left" (she went down to live in Hollowmere); at, when she began
## to sulk; lift: Brill winds the basket for you; best: your best time.

static var w := {}
static var _full = null
var _over: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SledData.T
static func _is() -> bool: return Save.d.get("sled") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("sled")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.sled = {}
	Save.d.sled.merge({"state": "", "at": 0.0, "lift": false, "best": 0.0, "turn": 0})
	_full = Save.d.sled
	return _full
static func state() -> String: return Save.d.sled.get("state", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func riding() -> bool: return on() and not w.ride.is_empty()
static func lifted() -> bool: return on() and w.lift >= 0
static func busy() -> bool: return riding() or lifted()
static func now() -> String: return SledWords.STEPS.get(state(), "")
## You can go down by yourself.
static func yours() -> bool: return state() in ["done", "left"]
## Nothing of this in the middle of what happens to the village.
static func _free() -> bool: return Kite.done() and not Storm.busy() and not Storm.rains()


# ---------------------------------------------------------------- where Wren is

## (Kite) She doesn't go down to Hollowmere while there is a race to win.
static func keeps() -> bool: return state() in ["asked", "first"]
static func home() -> Variant:
	if not keeps() or not _free(): return null
	if riding() and not w.wren.is_empty(): return spot(w.wren.y, w.wren.off)
	return sq(SledData.WREN_BASE) if on() and w.below else sq(SledData.WREN_TOP)


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != SledData.ZONE or not zone.map.has("gully"): return
	if keeps() and Skies.moved():      # (she has gone, and nobody is going to race you)
		_d().state = ""
		Save.d.quests.erase(SledData.QUEST)
		Save.d.pinned = Save.d.pinned.filter(func(x): return x != SledData.QUEST)
	if Skies.moved() and state() != "done": _d().state = "left"
	w = {"world": world, "zone": zone, "ride": {}, "lift": -1.0, "below": false, "wren": {}, "say": "", "say_t": 0.0, "look": Vector2.ZERO, "tracks": [], "puffs": [], "t": 0.0, "won": ""}
	for q in [SledData.LOW, SledData.HIGH]: Deep._disc(zone, sq(q) + Vector2(0, -44), 20, Storeys.walk(0))
	var v := Sled.new()
	v.name = "Sled"
	v.z_as_relative = false
	v.z_index = 1
	zone.add_child(v)
	v._over = v._layer(3, v._draw_over)
	v._words = v._layer(9, v._draw_words)
	v._words.visibility_layer = GameWorld.LABELS


## The middle of the gully at a height of the map, in squares.
static func middle(y: float) -> float:
	var l: Array = w.zone.map.gully.line
	for i in l.size() - 1:
		if y <= float(l[i + 1][1]): return lerpf(l[i][0], l[i + 1][0], clampf(inverse_lerp(l[i][1], l[i + 1][1], y), 0, 1))
	return l[-1][0]
static func spot(y: float, off: float) -> Vector2: return Vector2(middle(y) + off, y) * SledData.T
## The rocks, as [y, off].
static func rocks() -> Array:
	if not w.has("rocks"): w.rocks = w.zone.map.gully.rocks.map(func(q): return [float(q[1]), float(q[0]) - middle(q[1])])
	return w.rocks


# ---------------------------------------------------------------- what you can do

static func near(p: Vector2) -> String:
	if not on() or busy() or Run.fight > 0 or not _free(): return ""
	if state() != "sulk" and p.distance_to(sq(SledData.SLED)) < SledData.NEAR: return "sled:sled"
	if p.distance_to(sq(SledData.LOW)) < SledData.NEAR: return "sled:basket"
	return ""
static func prompt(what: String) -> String:
	if what == "sled:sled": return SledWords.P_RIDE if yours() else SledWords.P_LOOK
	return SledWords.P_UP if _d().lift and not Skies.moved() else SledWords.P_LOOK


static func use(what: String) -> void:
	match what:
		"sled:sled":
			if not yours(): return say(SledWords.NAME_ON_IT)
			if state() == "left" and not _d().get("seen", false):
				_d().seen = true
				return say(SledWords.LEFT)
			ride_down(false)
		"sled:basket":
			if Skies.moved(): return say(SledWords.BASKET_LATE)
			if not _d().lift: return say(SledWords.BASKET)
			lift(sq(SledData.HIGH) + Vector2(0, 34))


static func say(s: String) -> void:
	w.say = T(s)
	w.say_t = 0.0


static func lift(to: Vector2) -> void:
	w.lift = 0.0
	w.lift_to = to
	w.lift_from = Run.P.position
	for i in 4: Spells.release(i)
	Sound.play("creak", Run.P.position, 2, .7)
	Run.toast(T(SledWords.CREAKS), Color("#e8dcc0"))


# ---------------------------------------------------------------- the way down

static func ride_down(race: bool) -> void:
	for i in 4: Spells.release(i)
	Run.P.kx = 0
	Run.P.ky = 0
	Run.P.position = spot(SledData.FROM, .9 if race else 0.0)
	w.ride = {"y": SledData.FROM, "off": .9 if race else 0.0, "v": 0.0, "side": 0.0, "air": 0.0, "long": 1.0, "cd": 0.0, "boost": 0.0, "t": 0.0, "count": SledData.COUNT if race else 0.0, "race": race, "in": -1.0, "hits": 0, "jumped": false, "said": 0}
	w.tracks = []
	w.wren = {"y": SledData.FROM, "off": -.9, "v": 0.0, "side": 0.0, "air": 0.0, "in": -1.0} if race else {}
	Run.toast(T(SledWords.P_KEYS).format({"down": Controls.prompt("move_down"), "dash": Controls.prompt("dash")}), Color("#cfe8f8"))


## (Player) True while the sled, or the basket, takes you.
static func carry(P: Player, mv: Vector2, dt: float, jump: bool) -> bool:
	if not on(): return false
	if lifted(): return true
	if not riding(): return false
	var r: Dictionary = w.ride
	P.kx = 0
	P.ky = 0
	P.slide = Vector2.ZERO
	if r.count > 0:
		_counts(dt)
		if r.count > 0: return true
	step(r, mv, dt, jump and not r.jumped)
	r.jumped = jump
	if r.in < 0: r.t += dt
	if r.y >= SledData.LINE and r.in < 0:
		r.in = r.t
		if r.race: _in()
	P.position = spot(r.y, r.off)
	if r.air <= 0 and int(w.t * 30) % 2 == 0: w.tracks.append([P.position, r.off])
	if w.tracks.size() > 90: w.tracks.pop_front()
	if r.y >= SledData.END or r.in >= 0 and r.v < .4: _off()
	return true


## One step of whoever goes down, you or a test's hand.
static func step(r: Dictionary, mv: Vector2, dt: float, jump: bool) -> void:
	var D := SledData
	r.cd = maxf(0, r.cd - dt)
	r.boost = maxf(0, r.boost - dt)
	var flies: bool = r.air > 0
	if flies:
		r.air = maxf(0, r.air - dt)
		if r.air == 0:
			Sound.play("step", spot(r.y, r.off), 4, .6)
			_puff(spot(r.y, r.off), 7)
	else:
		var want := D.FAST + (D.BOOST if r.boost > 0 else 0.0)
		if mv.y > .5: want = D.BRAKE
		if absf(r.off) > D.SOFT: want = minf(want, D.SOFT_FAST)
		if r.y > D.LINE: want = lerpf(D.FAST, .3, clampf((r.y - D.LINE) / (D.END - D.LINE), 0, 1))
		r.v = move_toward(r.v, want, (D.GAIN if want > r.v else D.GAIN * 2.6) * dt)
		if mv.y > .5 and r.v > D.BRAKE + .4: _puff(spot(r.y, r.off), 1)
	r.side = lerpf(r.side, mv.x * D.STEER * (.35 if flies else 1.0), 1 - exp(-D.HOLD * (.4 if flies else 1.0) * dt))
	var blows := Peaks.gust(spot(r.y, r.off)) if Peaks.on() else ["", 0.0]
	var wind: float = D.BLOWN * sin(PI * blows[1]) * Nest.breath() if blows[0] == "blow" else .25 if Skies.flown() else 0.0
	r.off = clampf(r.off + (r.side + wind) * dt, -D.SIDE, D.SIDE)
	r.y += r.v * dt
	if r.air > 0: return
	for q in D.RAMPS: if absf(r.y - q[0]) < .35 and absf(r.off - q[1]) < D.RAMP_WIDE and r.v > 5:
		r.air = D.RAMP_AIR
		r.long = D.RAMP_AIR
		r.boost = D.BOOST_FOR + D.RAMP_AIR
		r.v = maxf(r.v, D.FAST) + 1.2
		Sound.play("gust", spot(r.y, r.off), -6, 1.7)
		return
	if jump and r.cd <= 0:
		r.air = D.AIR
		r.long = D.AIR
		r.cd = D.AGAIN + D.AIR
		Sound.play("dash", spot(r.y, r.off), -2, 1.1)
		return
	for q in rocks(): if absf(r.y + .2 - q[0]) < .55 and absf(r.off - q[1]) < D.ROCK:
		r.v *= D.CRASH
		r.boost = 0.0
		r.hits = r.get("hits", 0) + 1
		var s := signf(r.off - q[1]) if r.off != q[1] else 1.0
		if absf(q[1] + s * 1.15) > D.SOFT: s = -s
		r.off = q[1] + s * 1.0
		r.y = q[0] - .1
		if is_same(r, w.ride):
			Run.P.hp = maxf(1, Run.P.hp - Run.P.max * D.HURT)
			Run.shake = maxf(Run.shake, 5.0)
			Sound.play("hit_earth", Run.P.position, 0, 1.1)
		_puff(spot(r.y, r.off), 12)
		return


## The best place to be across the gully, from here: what Wren knows, and a test's hand.
static func line(y: float, off: float) -> float:
	var best := off
	var least := 1e9
	for i in 24:
		var o := -2.3 + i * .2
		var cost := absf(o - off) * .35 + maxf(0, absf(o) - 1.7)
		for q in rocks():
			var far: float = q[0] - y
			if far > -.8 and far < 8 and absf(o - q[1]) < 1.12: cost += 4 + (8 - far)
		for q in SledData.RAMPS:
			var far: float = q[0] - y
			if far > 0 and far < 9 and absf(o - q[1]) > .7: cost += .8
		if cost < least:
			least = cost
			best = o
	return best


static func _counts(dt: float) -> void:
	var r: Dictionary = w.ride
	var was: float = r.count
	r.count = maxf(0, r.count - dt)
	var second := state() == "first"
	for i in 3: if was > 2.0 - i + .01 and r.count <= 2.0 - i + .01 or i == 0 and was == SledData.COUNT:
		if r.said > i: continue
		r.said = i + 1
		Commission.say("wren", SledWords.EARLY if second and i == 1 else SledWords.COUNTS[i])
		Sound.play("ui_click", Run.P.position, 0, 1.0 + .3 * i)
	if second and r.count <= SledData.LEAVES[1]: _wren(dt)


static func _wren(dt: float) -> void:
	var q: Dictionary = w.wren
	if q.is_empty() or q.in >= 0 and q.y >= SledData.END - 1.4: return
	var pace: float = SledData.PACE[1 if state() == "first" else 0]
	if q.y > SledData.LINE: pace = lerpf(pace, .4, clampf((q.y - SledData.LINE) / 5, 0, 1))
	q.v = move_toward(q.v, pace, SledData.GAIN * dt)
	q.y += q.v * dt
	q.air = maxf(0, q.air - dt)
	for z in SledData.RAMPS: if absf(q.y - z[0]) < .2 and absf(q.off - z[1]) < 1 and q.air <= 0: q.air = SledData.RAMP_AIR
	q.off = move_toward(q.off, line(q.y, q.off), 3.4 * dt)
	if q.y >= SledData.LINE and q.in < 0: q.in = w.ride.get("t", 0.0)
	if Run.people.has("wren"): Run.people.wren.at = spot(q.y, q.off)


static func _in() -> void:
	var first: bool = w.wren.in < 0
	w.won = "you" if first else "wren"
	if first and (_d().best == 0 or w.ride.t < _d().best): _d().best = w.ride.t
	Run.toast(T(SledWords.WON if first else SledWords.LOST), Color("#fff3c4") if first else Color("#e8dcc0"))
	Sound.play("learn" if first else "fizzle", Run.P.position)
	if not first: return
	if state() == "asked": _d().state = "first"
	elif state() == "first":
		_d().state = "sulk"
		_d().at = Save.d.played
		w.silent = true
	Save.save()


static func _off() -> void:
	var race: bool = w.ride.race
	w.ride = {}
	w.below = race
	if race: w.wren = {}
	if race and Run.people.has("wren"): Run.people.wren.at = sq(SledData.WREN_BASE)
	Run.P.position = spot(SledData.END, 0) + Vector2(0, 20)
	Run.P.edge_t = 0.0


## (Player) Which way you look; (Peaks) how high your eyes are, and how far they see in the cloud, going down; (GameWorld) the view ahead.
static func facing() -> Variant: return PI / 2 - w.ride.side * .07 if riding() else null
static func eyes(h: float) -> float:
	if not riding(): return h
	var E := SledData.EYES
	for i in E.size() - 1: if w.ride.y <= E[i + 1][0]: return lerpf(E[i][1], E[i + 1][1], clampf(inverse_lerp(E[i][0], E[i + 1][0], w.ride.y), 0, 1))
	return E[-1][1]
static func sees() -> float: return SledData.SEES if riding() else 1.0
static func look_away() -> Vector2: return w.look if on() else Vector2.ZERO


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.say != "":
		w.say_t += dt
		if w.say_t > 9 or w.say_t > 2.5 and Run.P.move != Vector2.ZERO: w.say = ""
	w.look = w.look.lerp(Vector2(0, SledData.AHEAD) if riding() else Vector2.ZERO, 1 - exp(-3 * dt))
	for q in w.puffs: q.t += dt
	w.puffs = w.puffs.filter(func(q): return q.t < .7)
	if riding():
		if w.ride.count <= 0 and w.ride.race: _wren(dt)
		if w.ride.air <= 0 and w.ride.v > 3: _puff(spot(w.ride.y, w.ride.off), 1 if int(w.t * 60) % 3 == 0 else 0)
		for e: Enemy in Run.E: if e.trouble == "": e.aggro = false
	Sound.loop("sled", "wind_loop", riding() and w.ride.count <= 0, -16.0 + (w.ride.v if riding() else 0.0))
	if not lifted(): return
	var was: float = w.lift
	w.lift += dt / SledData.LIFT
	Run.P.kx = 0
	Run.P.ky = 0
	if w.lift < .5: Peaks.w.white = maxf(Peaks.w.white, smoothstep(.15, .48, w.lift))
	if was < .5 and w.lift >= .5:
		Run.P.position = w.lift_to
		Peaks.w.white = 1.0
		Peaks.w.h = Heights.along(w.zone, w.lift_to)
		(w.world as GameWorld).camera.reset_smoothing()
		if w.get("back", false):
			w.back = false
			w.below = false
			if Run.people.has("wren"): Run.people.wren.at = sq(SledData.WREN_TOP)
	if w.lift >= 1: w.lift = -1.0


static func _puff(p: Vector2, n: int) -> void:
	for i in n: w.puffs.append({"p": p + Vector2(randf_range(-16, 16), randf_range(-8, 10)), "v": Vector2(randf_range(-70, 70), randf_range(-90, 10)), "t": 0.0, "r": randf_range(3, 8)})


# ---------------------------------------------------------------- who says what

## (Calma) What there is to ask about it: Wren at home, and Brill of her basket.
static func asks(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Array:
	if not _free() or not Run.zone.id == SledData.ZONE: return []
	var W := SledWords
	if id == "brill" and not _d().lift: return [{"label": T(W.Q_LIFT), "fn": func():
		if not Skies.moved(): _d().lift = true
		Run.dialog_next = Quests._say(n, T(W.A_LIFT_LATE if Skies.moved() else W.A_LIFT), [{"label": T(KiteWords.BYE), "fn": close}])
		Save.save()
		reopen.call()}]
	if id != "wren" or state() != "" or Skies.moved(): return []
	return [{"label": T(W.Q_SLED), "fn": func():
		Run.dialog_next = Quests._say(n, T(W.A_SLED), [{"label": T(W.Q_ASK), "fn": func():
			ask()
			Run.dialog_next = Quests._say(n, T(W.A_ASK), [{"label": T(KiteWords.BYE), "fn": close}])
			reopen.call()}, {"label": T(KiteWords.BYE), "fn": close}])
		reopen.call()}]


static func ask() -> void:
	_d().state = "asked"
	Commission.start(SledData.QUEST)
	People.add("wren", "sled")
	Save.save()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if id != "wren" or not _is() or not _free() or Skies.moved(): return {}
	var W := SledWords
	var bye := {"label": T(W.Q_NOT), "fn": close}
	var turn := func(list: Array) -> String:
		_d().turn += 1
		return T(list[(int(_d().turn) - 1) % list.size()])
	match state():
		"asked", "first":
			if Run.zone.id != SledData.ZONE or not on(): return {}
			if w.below:
				var up := {"label": T(W.Q_UP), "fn": func():
					close.call()
					_d().lift = true
					w.back = true
					lift(sq(SledData.TOP) + Vector2(-30, 0))}
				return Quests._say(n, T(W.FIRST_SAY) if w.won == "you" else turn.call(W.LOST_SAY), [up, {"label": T(W.Q_LATER), "fn": func():
					Run.dialog_next = Quests._say(n, T(W.LATER), [{"label": T(KiteWords.BYE), "fn": close}])
					reopen.call()}])
			return Quests._say(n, turn.call(W.AT_TOP if state() == "asked" else W.AT_TOP2), [{"label": T(W.Q_READY), "fn": func():
				close.call()
				ride_down(true)}, {"label": T(W.Q_HOW), "fn": func():
				Run.dialog_next = Quests._say(n, T(W.A_HOW), [{"label": T(W.Q_READY), "fn": func():
					close.call()
					ride_down(true)}, bye])
				reopen.call()}, bye])
		"sulk":
			if Save.d.played - float(_d().at) < SledData.SULKS: return Quests._say(n, turn.call(W.SULK), [{"label": T(KiteWords.BYE), "fn": close}])
			return Quests._say(n, T(W.GIVES), [{"label": T(W.Q_THANKS), "fn": func():
				close.call()
				done()}])
		"done": if Storm.state() == "" and Run.rand() < .3: return Quests._say(n, turn.call(W.AFTER), [{"label": T(KiteWords.BYE), "fn": close}])
	return {}


static func done() -> void:
	_d().state = "done"
	_d().lift = true
	People.add("wren", "sled_done")
	Rules.gain_char_xp(SledData.XP)
	Save.d.quests[SledData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SledData.QUEST)
	Run.toast(T(SledWords.STEPS.done), Color("#fff3c4"))
	Sound.play("learn")
	Save.save()


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	Kite.rehearse(world, "village")
	Save.d.quests.erase(SledData.QUEST)
	Save.d.erase("sled")
	if int(Save.d.played / KarmaData.DAY) % 2 == 1: Save.d.played += KarmaData.DAY
	if what != "wren":
		ask()
		_d().state = {"race": "asked", "second": "first", "sulk": "sulk"}.get(what, "done")
		_d().lift = true
		if what == "sulk": _d().at = Save.d.played - SledData.SULKS - 1
		if what in ["yours", "basket"]: Save.d.quests[SledData.QUEST].state = "done"
	world.enter_zone(SledData.ZONE, sq({"wren": [60.6, 72.0], "sulk": [60.6, 72.0], "basket": [50.0, 130.0]}.get(what, [99.8, 43.0])))


# ---------------------------------------------------------------- drawing (stand-ins)

func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _process(_dt: float) -> void:
	if not on() or Run.P == null or not is_same(w.zone, get_parent()): return
	for n in [self, _over, _words]: n.queue_redraw()


static func _sees(p: Vector2) -> bool: return Run.P.position.distance_to(p) < 1500


func _draw() -> void:
	if not on() or Run.P == null or not is_same(w.zone, get_parent()): return
	for q in SledData.RAMPS: if _sees(spot(q[0], q[1])): _ramp(spot(q[0], q[1]))
	if _sees(spot(SledData.LINE, 0)): _cloth()
	for i in range(1, w.tracks.size()):
		var a: Vector2 = w.tracks[i - 1][0]
		var b: Vector2 = w.tracks[i][0]
		if a.distance_to(b) > 60: continue
		var n := a.direction_to(b).orthogonal() * 9
		for s in [-1, 1]: draw_line(a + n * s, b + n * s, Color("#9fb4cc", .55 * i / w.tracks.size()), 3, true)
	if riding() and not w.wren.is_empty(): _rider(self, spot(w.wren.y, w.wren.off), w.wren.air / SledData.RAMP_AIR, 0.0, Color("#c8503c"))      # (under her)
	for k in 2:
		var p := sq([SledData.LOW, SledData.HIGH][k])
		if _sees(p) and Kite.done(): _basket(p, k == 1)
	if Kite.done() and not Storm.rains():
		if state() != "sulk" and not riding() and _sees(sq(SledData.SLED)): _board(self, sq(SledData.SLED), -.35, 1.0)
		if state() in ["asked", "first"] and not riding() and w.below: _board(self, sq(SledData.WREN_BASE) + Vector2(44, 12), .8, 1.0)


## A long wooden sled with iron under it, seen from above: slats across two runners that curl up at the front (downhill).
static func _board(ci: Node2D, p: Vector2, turn: float, k: float, c := Color("#a86b3c")) -> void:
	ci.draw_set_transform(p + Vector2(4, 7), turn, Vector2.ONE * k)
	ci.draw_rect(Rect2(-17, -30, 34, 62), Color(.1, .14, .25, .3))
	ci.draw_set_transform(p, turn, Vector2.ONE * k)
	for s in [-1, 1]:
		var run := PackedVector2Array([Vector2(s * 13, -30), Vector2(s * 13, 26), Vector2(s * 11, 36), Vector2(s * 5, 40)])
		ci.draw_polyline(run, Color("#1c1712"), 8, true)
		ci.draw_polyline(run, c.darkened(.32), 5, true)
	for i in 5:
		var y := -27.0 + i * 11.5
		ci.draw_rect(Rect2(-18, y - 1.5, 36, 11), Color("#1c1712"))
		ci.draw_rect(Rect2(-16.5, y, 33, 8), c.lightened(.08 * (i % 2)))
		ci.draw_line(Vector2(-16, y + 1.5), Vector2(16, y + 1.5), Color(1, 1, 1, .18), 1.4)
	var rope := PackedVector2Array([Vector2(-11, 34), Vector2(-7, 24), Vector2(0, 14), Vector2(7, 24), Vector2(11, 34)])
	ci.draw_polyline(rope, Color("#1c1712"), 3.6, true)
	ci.draw_polyline(rope, Color("#d8c59a"), 2, true)
	ci.draw_set_transform(Vector2.ZERO)


## Hard snow, blown into a ridge: lit along its lip, blue under it.
func _ramp(p: Vector2) -> void:
	var r := SledData.RAMP_WIDE * SledData.T
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for i in 13:
		var u := i / 6.0 - 1
		top.append(p + Vector2(u * r * 1.1, -34 * (1 - u * u) - 4))
		low.append(p + Vector2(u * r * 1.1, 13 * (1 - u * u * .5)))
	var back := low.duplicate()
	back.reverse()
	draw_colored_polygon(top + back, Color("#cfe2f2"))
	for k in 3: draw_line(p + Vector2(-r * .6 + k * r * .5, -22 + absf(k - 1) * 9), p + Vector2(-r * .66 + k * r * .55, 5), Color(1, 1, 1, .8), 4, true)
	draw_polyline(low, Color("#6f8fb4"), 9, true)
	draw_polyline(low, Color("#ffffff"), 4, true)


## Two poles and a red cloth between them, across the end.
func _cloth() -> void:
	var a := spot(SledData.LINE, -3.1)
	var b := spot(SledData.LINE, 3.1)
	var n := 16
	for i in n:
		var p := a.lerp(b, i / float(n))
		var q := a.lerp(b, (i + 1) / float(n))
		draw_line(p, q, Color("#c8503c", .9) if i % 2 else Color("#f2ead8", .9), 9)
	for p in [a, b]:
		draw_circle(p + Vector2(3, 4), 8, Color(0, 0, 0, .3), true, -1, true)
		draw_circle(p, 8, Color("#241a11"), true, -1, true)
		draw_circle(p, 6, Color("#a8743f"), true, -1, true)
		draw_circle(p - Vector2(1.5, 1.5), 2.6, Color("#d8a468"), true, -1, true)


## A big wicker basket on its rope; above, with the beam it hangs from.
func _basket(p: Vector2, high: bool) -> void:
	p += Vector2(0, -44)
	if high:
		draw_line(p + Vector2(-54, -8), p + Vector2(54, -8), Color("#1c1712"), 15, true)
		draw_line(p + Vector2(-52, -8), p + Vector2(52, -8), Color("#7a5530"), 10, true)
	draw_circle(p + Vector2(5, 8), 30, Color(0, 0, 0, .3), true, -1, true)
	draw_circle(p, 30, Color("#1c1712"), true, -1, true)
	draw_circle(p, 27.5, Color("#a67f45"), true, -1, true)
	for i in 22:
		var a := TAU * i / 22
		draw_arc(p, 25, a, a + .17, 4, Color("#d2aa68"), 5, true)
	draw_circle(p, 20, Color("#1c1712"), true, -1, true)
	draw_circle(p + Vector2(1.5, 2), 18.5, Color("#6b4d28"), true, -1, true)
	for i in 5: draw_line(p + Vector2(-15, -10 + i * 6), p + Vector2(15, -10 + i * 6), Color("#8a6535"), 2.4, true)
	for i in 4:
		var u := Vector2.from_angle(PI / 4 + i * PI / 2)
		draw_line(p + u * 25, p, Color("#1c1712"), 4.4, true)
		draw_line(p + u * 25, p, Color("#d8c59a"), 2.6, true)
	draw_circle(p, 5, Color("#1c1712"), true, -1, true)
	draw_circle(p, 3.4, Color("#8d9096"), true, -1, true)


func _draw_over() -> void:
	if not on() or Run.P == null or not is_same(w.zone, get_parent()): return
	for q in w.puffs:
		var k: float = q.t / .7
		_over.draw_circle(q.p + q.v * q.t, q.r * (1 + k), Color(1, 1, 1, .75 * (1 - k)), true, -1, true)
	if not riding(): return
	var r: Dictionary = w.ride
	_rider(_over, Run.P.position, r.air / r.long, -r.side * .07, Color("#a86b3c"))


func _rider(ci: Node2D, p: Vector2, k: float, turn: float, c: Color) -> void:
	var h := 34 * sin(PI * clampf(k, 0, 1))
	if h > 1:
		ci.draw_set_transform(p + Vector2(h * .5, h * .9), turn, Vector2.ONE)
		ci.draw_rect(Rect2(-17, -30, 34, 66), Color(.1, .14, .25, .26))
	_board(ci, p, turn, 1 + h / 150, c)


func _draw_words() -> void:
	if not on() or Run.quiet or Run.P == null or not is_same(w.zone, get_parent()): return
	if w.say != "": TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), w.say, minf(1, w.say_t * 5))
	elif Run.talk_to.begins_with("sled:"): Look.wtext(_words, Look.BODY, 14, T(prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))
	if riding() and w.ride.count > 0 and w.ride.race:
		Look.wtext(_words, Look.BODY_BOLD, 40, str(ceili(w.ride.count)), Run.P.position + Vector2(0, -110), Color("#fff3c4"))

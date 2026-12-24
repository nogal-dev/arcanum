class_name Foundry
extends Node2D
## Ottar's foundry and its commission, the orb's (v0.100, docs/capital-talleres.md; numbers and words in HallData). A bell
## sits in the casting pit inside its clay. Where the clay has cracked it glows, and an orb there brings that piece down;
## on bare bronze it leaves a nick, and three spoil the bell. The table stands still, then turns, then turns both ways.
## At the end you strike the bell itself, once: it keeps the element's voice, and hangs in the market's belfry.
##
## The save: Save.d.bell = {state: "" | "on" | "sing" | "ready" | "done", off: [pieces down], nicks, spoiled, el}.

const ZONE := "foundry"
static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func on(zone: Zone) -> bool: return zone != null and zone.id == ZONE
static func pit() -> Vector2: return Vector2(HallData.PIT[0], HallData.PIT[1]) * HallData.T
static func state() -> String: return _d().state


static func _d() -> Dictionary:
	if not Save.d.get("bell") is Dictionary: Save.d.bell = {}
	Save.d.bell.merge({"state": "", "off": [], "nicks": 0, "spoiled": 0, "el": ""})
	return Save.d.bell


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id in ["capgate", "workshops"] and state() == "done":
		var b := Belfry.new()
		b.name = "Belfry"
		b.z_as_relative = false
		b.z_index = 7
		zone.add_child(b)
	if not on(zone): return
	w = {"world": world, "rot": 0.0, "cap": 0.0, "dir": 1.0, "spin": 0.0, "back": 3.5, "bits": [], "shake": 0.0, "lift": 1.0 if state() == "sing" else 0.0, "ring": -1.0, "said": -9.0, "noise": 2.0, "hit": -9.0, "blow": [], "settle": 0.0}
	if state() in ["", "on", "sing"]: w.aim = Spire._stand_in(world, pit(), HallData.MOULD_R, "bell")
	var view := Foundry.new()
	view.name = "Foundry"
	view.z_index = 1
	zone.add_child(view)


# ---------------------------------------------------------------- the clay

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "bell"
## The round you are in: 0, 1 or 2.
static func round_() -> int: return mini(_d().off.size() / 4, 2)
static func weak() -> Array: return HallData.ROUNDS[round_()].weak.filter(func(i): return not _gone(i))
static func _gone(i: int) -> bool: return _d().off.any(func(k): return int(k) == i)


## The piece of clay that faces a point.
static func piece_at(p: Vector2) -> int:
	return int(floorf(wrapf((p - pit()).angle() - w.rot - PI / 2 + PI / HallData.STAVES, 0, TAU) / TAU * HallData.STAVES)) % HallData.STAVES
## The middle of a piece, as an angle in the world.
static func angle_of(i: int) -> float: return w.rot + PI / 2 + i * TAU / HallData.STAVES
## How far the clay's picture is turned for its first piece to be there (in it, that one goes from north to thirty degrees).
static func clay_turn() -> float: return w.rot + deg_to_rad(165.0)


static func hit(_e: Enemy, el: String, form: String, at: Vector2) -> void:
	var d := _d()
	if form == "" or w.ring >= 0 or (d.state == "sing" and w.lift < 1): return
	if form != "orb":
		_shout("shape")
		return
	if d.state == "": _shout("early")
	elif d.state == "sing": _strike(el)
	elif d.state == "on" and Run.time - w.hit > HallData.ONE_BLOW:
		# a throw is one blow, however many orbs yours has become by now: the best of them counts (update settles it)
		w.blow.append({"i": piece_at(at), "at": at, "el": el})
		if w.blow.size() == 1: w.settle = HallData.SETTLE


static func _settle() -> void:
	var best: Dictionary = w.blow[0]
	var rank := func(i: int) -> int: return 2 if i in weak() else 1 if _gone(i) else 0
	for b in w.blow: if rank.call(b.i) > rank.call(best.i): best = b
	w.blow = []
	w.hit = Run.time
	match rank.call(best.i):
		2: _break(best.i, best.el)
		1: _nick(best.at)
		0:
			Sound.play("hit_earth", best.at, -8)
			w.shake = .15
			_chips(best.i, 4, Color.WHITE)
			_shout("sound")


static func _break(i: int, el: String) -> void:
	var d := _d()
	var before := round_()
	d.off.append(i)
	Sound.play("hit_earth", pit())
	Sound.play("bell", pit(), -14, HallData.PITCH * 2)
	w.shake = .3
	_chips(i, 14, Color.WHITE.lerp(Color(MagicData.ELEMENTS[el].c), .3))
	if d.off.size() == 1: _shout("first", true)
	if d.off.size() >= HallData.STAVES:
		d.state = "sing"
		w.lift = 0.0
		Sound.play("creak", pit())
		if d.nicks == 0: _shout("clean", true)
	elif round_() != before:
		_lad(HallData.LAD.turn if round_() == 1 else HallData.LAD.fast)
		Sound.play("creak", pit(), 0, .8)
	Save.save()


static func _nick(at: Vector2) -> void:
	var d := _d()
	d.nicks += 1
	Sound.play("hit_steel", at)
	Sound.play("bell", pit(), -4, HallData.PITCH * 1.5)
	w.shake = .5
	Run.shake = maxf(Run.shake, .25)
	Run.txt(pit().x, pit().y - HallData.PIT_R * HallData.T - 26, T("Nicks: {n} of {m}").format({"n": d.nicks, "m": HallData.NICKS}), Color("#ffb08a"), true)
	if d.nicks >= HallData.NICKS:
		d.nicks = 0
		d.off = []
		d.spoiled += 1
		w.rot = 0.0
		w.spin = 0.0
		Run.fade = 1.2
		_shout("spoiled", true)
	else: _shout("last_nick" if d.nicks == HallData.NICKS - 1 else "nick", true)
	Save.save()


## The one blow it was waiting for.
static func _strike(el: String) -> void:
	var d := _d()
	d.el = el
	d.state = "ready"
	w.ring = 0.0
	w.tolls = 0
	Save.d.quests[HallData.QUEST].state = "ready"      # (said once it has rung)
	if w.has("aim") and is_instance_valid(w.aim): w.aim.hp = 0; w.aim.no_death = true
	w.erase("aim")
	Save.save()


static func _chips(i: int, n: int, c: Color) -> void:
	var a := angle_of(i)
	for k in n:
		var u := Vector2.from_angle(a + randf_range(-.24, .24))
		w.bits.append({"p": pit() + u * HallData.T * HallData.MOULD_R * randf_range(.6, 1), "v": u * randf_range(50, 190), "r": randf_range(3, 9), "s": randf_range(-6, 6), "a": randf() * TAU, "t": 1.0, "c": c.darkened(randf() * .3), "is": 1 + randi() % 6})


## Ottar, from where he stands; what matters is said at once, the rest now and then.
static func _shout(what: String, now := false) -> void:
	if not now and Run.time - w.said < 2.6: return
	w.said = Run.time
	_say("founder", HallData.BARKS[what][randi() % HallData.BARKS[what].size()])
static func _lad(line: String) -> void: _say("foundry_lad", line)
static func _say(id: String, line: String) -> void: Commission.say(id, line)


# ---------------------------------------------------------------- the talk

static func now() -> String: return HallData.NOW.get(state(), Quests.def(HallData.QUEST).desc)


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := _d()
	var bye := [{"label": T("Farewell"), "fn": close}]
	if id == "bell_ringer" and d.state == "done" and Run.rand() < .5: return Quests._say(n, T(HallData.RINGER), bye)
	if not on(Run.zone): return {}
	if id == "foundry_lad" and d.state == "on" and round_() > 0: return Quests._say(n, T(HallData.LAD.turn), bye)
	if id != "founder": return {}
	if Karma.hostile("workshops"): return Quests._say(n, T(HallData.COLD), [{"label": T("Leave"), "fn": close}])
	var take := {"label": T(HallData.TAKE), "fn": func():
		begin()
		close.call()}
	match d.state:
		"": return Quests._say(n, T(HallData.ASK), [take, {"label": T(HallData.HOW), "fn": func():
			Run.dialog_next = Quests._say(n, T(HallData.TOLD), [take, {"label": T("Not now"), "fn": close}])
			reopen.call()}, {"label": T("Not now"), "fn": close}])
		"on": return Quests._say(n, T(HallData.WORKING), [{"label": T("On my way"), "fn": close}, {"label": T(HallData.HOW), "fn": func():
			Run.dialog_next = Quests._say(n, T(HallData.TOLD), [{"label": T("On my way"), "fn": close}])
			reopen.call()}])
		"sing": return Quests._say(n, T(HallData.SING_ASK), [{"label": T("On my way"), "fn": close}])
		"ready":
			var xp: int = Quests.def(HallData.QUEST).xp
			return Quests._say(n, T(HallData.VOICE[d.el]) + " " + T(HallData.DONE_ASK if d.nicks > 0 or d.spoiled > 0 else HallData.DONE_CLEAN), [{"label": T(HallData.LEARN).format({"xp": xp}), "fn": func():
				reward()
				close.call()}])
		"done": return Quests._say(n, Commission.chat(id, HallData.AFTER), bye)
	return {}


static func begin() -> void:
	_d().state = "on"
	Commission.start(HallData.QUEST)
	_say("founder", HallData.GO)


static func reward() -> void:
	_d().state = "done"
	Commission.finish(HallData.QUEST, "orb", HallData.LEARNED)


## Tam goes round with his capstan while there is work, both hands on its bar.
static func cap() -> Vector2: return Vector2(HallData.CAP[0], HallData.CAP[1]) * HallData.T
static func _bar() -> float: return w.cap + deg_to_rad(116)
static func home(id: String) -> Variant:
	if id != "foundry_lad" or w.is_empty() or not on(Run.zone) or state() != "on": return null
	return cap() + Vector2.from_angle(_bar()) * HallData.CAP_HOLD - Vector2.from_angle(facing(id)) * 14
static func facing(id: String) -> Variant:
	return _bar() + PI / 2 if id == "foundry_lad" and not w.is_empty() and on(Run.zone) and state() == "on" else null


# ---------------------------------------------------------------- its time

static func update(dt: float) -> void:
	if not on(Run.zone) or w.is_empty(): return
	var d := _d()
	w.shake = maxf(0, w.shake - dt)
	if not w.blow.is_empty():
		w.settle -= dt
		if w.settle <= 0: _settle()
	var R: Dictionary = HallData.ROUNDS[round_()]
	var want: float = deg_to_rad(R.turn) * w.dir if d.state == "on" else 0.0
	if d.state == "on" and R.has("back"):
		w.back -= dt
		if w.back <= 0:
			w.back = randf_range(R.back[0], R.back[1])
			w.dir = -w.dir
			_lad(HallData.LAD.back[randi() % 2])
			Sound.play("creak", pit(), -4)
	w.spin = move_toward(w.spin, want, dt * .9)
	w.rot += w.spin * dt
	w.cap += w.spin * dt * (HallData.MOULD_R * HallData.T + 14) / HallData.CAP_DRUM
	if d.state == "sing": w.lift = minf(1, w.lift + dt / HallData.HOIST)
	if w.ring >= 0:
		w.ring += dt
		if w.tolls < 3 and w.ring > w.tolls * 1.15:
			w.tolls += 1
			Sound.play("bell", pit(), 2, HallData.PITCH)
			Sound.play("hit_" + d.el, pit(), -10)
			Run.shake = maxf(Run.shake, .2)
			if w.tolls == 3: Commission.ready(HallData.QUEST)
		if w.ring > HallData.RINGS: w.ring = -1.0
	for b in w.bits:
		b.p += b.v * dt
		b.v *= exp(-3.5 * dt)
		b.a += b.s * dt
		b.t -= dt * .7
	w.bits = w.bits.filter(func(b): return b.t > 0)
	# the furnaces roar, and someone hammers at the benches
	var far := 1e9
	for q in HallData.FIRES: far = minf(far, Run.P.position.distance_to(Vector2(q[0], q[1]) * HallData.T))
	Sound.loop("furnace", "furnace", true, lerpf(0, -14, clampf(far / 900.0, 0, 1)))
	w.noise -= dt
	if w.noise <= 0:
		w.beats = int(w.get("beats", 0)) - 1
		w.noise = .62 if w.beats > 0 else randf_range(5, 9)
		if w.beats <= 0: w.beats = randi_range(3, 6)
		Sound.play("hammer", Vector2(4.5, 14.5) * HallData.T, -7, .72 * randf_range(.97, 1.03))


func _process(_dt: float) -> void: queue_redraw()


# ---------------------------------------------------------------- how it looks

const INK := Color("#15131a")
const CAPSTAN := preload("res://assets/halls/capstan.png")

func _draw() -> void:
	if Foundry.w.is_empty(): return
	var c := Foundry.pit()
	var TT := HallData.T
	var d := Foundry._d()
	var t := Run.time
	# the furnaces' glow on the floor
	for q in HallData.FIRES:
		for k in 7:
			var pts := PackedVector2Array()                # (it stops at the walls of the hall)
			for i in 48: pts.append((Vector2(q[0], q[1] + .9) + Vector2.from_angle(i * TAU / 48) * (1.4 + k * .62)).clamp(Vector2(3.1, 3.1), Vector2(23.9, 20.9)) * TT)
			draw_colored_polygon(pts, Color(1, .5, .16, .034 + .006 * sin(t * 6.1 + q[0] + k)))
	for q in HallData.BATHS: _bath(Vector2(q[0], q[1]) * TT, q[2] * TT, q[0])
	# the pit, with its kerb and its ladder, and the iron table that turns in it
	QuestArt.pic(self, "pit", c)
	for q in [-1.0, 1.0]:                                  # (each channel's end is cut through to the pit's mouth, and the last of the bronze set in it)
		draw_rect(Rect2(c + Vector2(3.2 * q - .15, -.25) * TT, Vector2(.3, .5) * TT), Color("#40403e"))
		for y in [-.25, .25]: draw_line(c + Vector2(3.05 * q, y) * TT, c + Vector2(3.35 * q, y) * TT, INK, 1.6)
		draw_rect(Rect2(c + Vector2(3.22 * q - .2, -.13) * TT, Vector2(.4, .26) * TT), Color("#8a6d3d"))
		draw_circle(c + Vector2(3.42 * q, 0) * TT, .13 * TT, Color("#8a6d3d"))
	QuestArt.pic(self, "table", c, w_rot(), 1.0, Color.WHITE, Vector2(6, 9))
	var r := HallData.MOULD_R * TT
	var rim := HallData.TABLE_R * TT - 3
	# the chain from Tam's capstan: off its drum, and round the table's rim
	var cap := Foundry.cap()
	draw_circle(cap + Vector2(5, 8), 31, Color(0, 0, 0, .3))
	for i in 4:
		var u := Vector2.from_angle(Foundry._bar() + i * PI / 2)
		draw_line(cap + Vector2(5, 8) + u * 28, cap + Vector2(5, 8) + u * 42, Color(0, 0, 0, .3), 6)
	var side := Vector2.from_angle((cap - c).angle() + acos((rim - HallData.CAP_DRUM) / cap.distance_to(c)))
	var from := cap + side * HallData.CAP_DRUM
	var to := c + side * rim
	var dir := (to - from).normalized()
	var n := int(from.distance_to(to) / 9)
	for i in n:
		var p := from + dir * (i * 9 + fposmod(w_rot() * rim, 9))
		draw_arc(p, 4.2, 0, TAU, 10, INK, 3.4)
		draw_arc(p, 4.2, 0, TAU, 10, Color("#8a8478"), 1.6)
	draw_set_transform(cap, Foundry.w.cap)
	draw_texture_rect(CAPSTAN, Rect2(-43.2, -43.2, 86.4, 86.4), false)
	draw_set_transform(Vector2.ZERO)
	Commission.arms(self, "foundry_lad", 15, Color("#a63d47"))
	if d.state == "done": return
	var jolt: Vector2 = Vector2(sin(t * 71), cos(t * 63)) * 4 * Foundry.w.shake
	var up: float = smoothstep(0, 1, Foundry.w.lift) if d.state in ["sing", "ready"] else 0.0
	var ring: float = Foundry.w.ring
	if ring >= 0: jolt += Vector2(sin(ring * 9.0), 0) * 9 * exp(-ring * .8)
	# its shadow: farther from it the higher it hangs
	for k in 4: draw_circle(c + Vector2(6, 8) + Vector2(46, 58) * up, (r if d.state in ["", "on"] else HallData.BELL_R * TT) * (1.03 + .05 * k * up), Color(0, 0, 0, .16))
	_bell(c + jolt, HallData.BELL_R * TT * (1 + .34 * up), d)
	if d.state in ["", "on"]: _clay(c + jolt, r, d, t)
	elif up > 0: _girder(c, jolt, up)
	for b in Foundry.w.bits: QuestArt.pic(self, "bit-%d" % b.is, b.p, b.a, b.r / 7.0, Color(b.c, minf(1, b.t * 2)), Vector2(3, 4))
	if ring >= 0:
		var col := Color(MagicData.ELEMENTS[d.el].c)
		for i in 7:
			var k := (ring - i * .5) / 2.4
			if k > 0 and k < 1: draw_arc(c, r * .8 + k * 760, 0, TAU, 96, Color(col, (1 - k) * .75), 7 * (1 - k) + 1.5, true)


## The bronze in a furnace, molten: smooth and bright, hottest in the middle, turning slowly on itself, with a skin that
## forms against the wall and is drawn in again, and a bubble now and then.
func _bath(c: Vector2, r: float, seed_: float) -> void:
	var t := Run.time
	var s := r / 45.6      # (its strokes, thinner in a small one)
	draw_circle(c, r + 1.5, INK)
	draw_circle(c, r, Color("#9c3010"))
	var heart := c + Vector2(sin(t * .31 + seed_), cos(t * .23 + seed_)) * r * .06
	for k in 12:
		var h := k / 11.0
		var col := Color("#d9541a").lerp(Color("#ffa132"), smoothstep(0, .45, h)).lerp(Color("#ffdc7c"), smoothstep(.4, 1, h))
		draw_circle(c.lerp(heart, h), r * lerpf(.965, .2, h), col.lightened(.03 * sin(t * 1.7 + k * .6)), true, -1, true)
	# currents: long soft streaks that go round, some lighter and some darker
	for k in 11:
		var at: float = Effects.hh(k * 3.3 + seed_)
		var out: float = r * lerpf(.2, .86, sqrt(at))
		var a0: float = k * 2.4 + t * lerpf(.34, .1, at) * (1.0 if k % 4 else -.6)
		var long: float = lerpf(1.7, .75, at) * (.7 + .5 * Effects.hh(k * 7.1))
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		var light := k % 3 != 0
		for i in 17:
			var u := i / 16.0
			var a := a0 + u * long
			pts.append(c + Vector2.from_angle(a) * out * (1 + .07 * sin(a * 3 + k + t * .4) - .1 * u))
			cols.append(Color(Color("#fff0b4") if light else Color("#e0641c"), (.5 if light else .38) * sin(u * PI) * (.75 + .25 * sin(t * .9 + k * 1.7))))
		draw_polyline_colors(pts, cols, (2.2 + 2.4 * Effects.hh(k * 5.9)) * s, true)
	# the skin at the wall, thin and never whole
	for k in 7:
		var a0 := k * TAU / 7 + t * .05 + Effects.hh(k + seed_) * .5
		var there := smoothstep(-.3, .8, sin(t * .27 + k * 2.1 + seed_))
		if there <= 0: continue
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		for i in 11:
			var u := i / 10.0
			pts.append(c + Vector2.from_angle(a0 + u * .62) * r * (.94 - .025 * sin(u * 9 + k)))
			cols.append(Color(.42, .12, .05, .6 * there * sin(u * PI)))
		draw_polyline_colors(pts, cols, 4.0 * s, true)
	for k in 3:
		var h := fmod(t * .37 + k / 3.0 + seed_ * .13, 1.0)
		var n := floorf(t * .37 + k / 3.0 + seed_ * .13)
		var p := c + Vector2.from_angle(n * 2.4 + k * 2.1) * r * .72 * Effects.hh(n * 1.3 + k * 4.7)
		if h < .16: draw_circle(p, (1 + h * 19) * s, Color(1, .95, .74, .75), true, -1, true)
		elif h < .5: draw_arc(p, (4 + (h - .16) * 32) * s, 0, TAU, 28, Color(1, .96, .78, .6 * (1 - (h - .16) / .34)), 1.6, true)
	# lit from below: the edge of the mouth glows
	draw_arc(c, r + .5, 0, TAU, 64, Color(1, .72, .3, .32 + .06 * sin(t * 5 + seed_)), 2.4, true)


func w_rot() -> float: return Foundry.w.rot


func _bell(c: Vector2, r: float, d: Dictionary) -> void:
	var tex: Texture2D = _bronze
	var s := r / 97.0          # (its own radius in the picture)
	# (dull with ash while it is in the pit; it shines once it is out)
	var dull: float = 0.0 if d.state == "ready" else 1.0 - Foundry.w.lift
	var col := Color.WHITE.lerp(Color(.66, .56, .5), dull) if d.el == "" else Color.WHITE.lerp(Color(MagicData.ELEMENTS[d.el].c).lightened(.3), .6)
	draw_texture_rect(tex, Rect2(c - tex.get_size() * s / 2, tex.get_size() * s), false, col)
	if Foundry.w.ring >= 0: draw_circle(c, r * 1.02, Color(Color(MagicData.ELEMENTS[d.el].c).lightened(.5), .75 * exp(-fmod(Foundry.w.ring, 1.15) * 4.0)))
	for i in int(d.nicks):
		# (where the clay is already gone, so it shows)
		var p := c + Vector2.from_angle(w_rot() + 1.1 + i * 2.2 if d.off.is_empty() else Foundry.angle_of(int(d.off[(i * 3) % d.off.size()]))) * r * .8
		var n := (p - c).normalized()
		draw_colored_polygon(PackedVector2Array([p + n * 12 + n.orthogonal() * 9, p - n * 13, p + n * 12 - n.orthogonal() * 9]), INK)
		draw_line(p + n * 9 + n.orthogonal() * 6, p - n * 9, Color("#ffe9b0"), 2.2)


## The clay, baked round the bell and bound with iron, in twelve pieces that share one frame. Where a neighbour has fallen
## you see how thick they are.
func _clay(c: Vector2, r: float, d: Dictionary, t: float) -> void:
	var N := HallData.STAVES
	var open: Array = Foundry.weak() if d.state == "on" else []
	var left := range(N).filter(func(i): return not Foundry._gone(i))
	var turn := Foundry.clay_turn()
	for i in left: QuestArt.pic(self, "clay-%d" % (i + 1), c + Vector2(7, 9), turn, 1.0, Color(0, 0, 0, .34))      # its shadow on the bronze
	for i in left: QuestArt.pic(self, "clay-%d" % (i + 1), c, turn)
	for i in left:
		if Foundry._gone((i + N - 1) % N): QuestArt.pic(self, "clay-%da" % (i + 1), c, turn)
		if Foundry._gone((i + 1) % N): QuestArt.pic(self, "clay-%db" % (i + 1), c, turn)
	QuestArt.pic(self, "clay-cap", c, turn)
	for i in left: if i in open: _crack(c, r, i, t)


## What it hangs from once it is out: a beam run across the pit on its two trestles, and its pulley.
func _girder(c: Vector2, jolt: Vector2, up: float) -> void:
	QuestArt.pic(self, "beam", c, 0.0, 1.0, Color(1, 1, 1, up))
	QuestArt.pic(self, "pulley", c + jolt * .2, 0.0, 1.0, Color(1, 1, 1, up))


func _crack(c: Vector2, r: float, i: int, t: float) -> void:
	var beat := .82 + .18 * sin(t * 4.2)      # (all together: a crack is lit or it isn't)
	var a := Foundry.angle_of(i)
	var line := PackedVector2Array()
	for q in QuestArt.info().cracks[i]: line.append(c + ((Vector2(q[0], q[1]) - Vector2.ONE * HallData.MOULD_R) * HallData.T).rotated(Foundry.clay_turn()))
	var all := [line]
	for k in 2:                               # and two that branch off it, one to each side
		var from := 4 + k * 2
		var side := PI / HallData.STAVES * (.62 if (k + i) % 2 else -.62)
		var pts := PackedVector2Array([line[from]])
		for q in 4: pts.append(c + Vector2.from_angle(lerp_angle((line[from] - c).angle(), a + side, (q + 1) / 4.0) + .05 * sin(q * 2.3 + i * 1.7)) * lerpf(line[from].distance_to(c), r - 4 - 9 * k, (q + 1) / 4.0))
		all.append(pts)
	for k in 3:
		var thin := 1.0 if k == 0 else .66
		draw_polyline(all[k], Color(1, .42, .1, .3 * beat), 12 * thin, true)
		draw_polyline(all[k], INK, 6.0 * thin, true)
		draw_polyline(all[k], Color(1, .55, .16, beat), 3.8 * thin, true)
		draw_polyline(all[k], Color(1, .93, .66, beat), 1.6 * thin, true)
	# what escapes from it
	for k in 3:
		var h := fmod(t * .55 + k / 3.0 + i * .29, 1.0)
		var p := c + Vector2.from_angle(a + sin(h * 4 + i) * .08) * (r * .8 + h * 52)
		draw_circle(p, 4 + h * 13, Color(.95, .88, .8, .26 * (1 - h) * smoothstep(0, .2, h)))


var _bronze: Texture2D = load("res://assets/halls/bell.png")


## Your bell in the market's belfry: it tolls now and then, in both quarters, and its element spreads over the roofs.
class Belfry extends Node2D:
	var next := 14.0
	var t := -1.0
	var n := 0
	var at := Vector2.ZERO

	func _ready() -> void:
		var z: Zone = get_parent()
		for h in z.map.get("houses", []): if h.id == "bell": at = Vector2(h.x + h.w / 2, h.y + h.h / 2)
		# (from the workshops it is heard from the north, beyond the avenue)
		if at == Vector2.ZERO: at = Vector2(z.size.x * .45, -500)

	func _process(dt: float) -> void:
		if not Hush.silent() and Homes.ring.is_empty(): next -= dt
		if next <= 0:
			next = randf_range(HallData.TOLL[0], HallData.TOLL[1])
			t = 0.0
			n = 0
		if t < 0: return
		t += dt
		if n < 3 and t > n * 1.3:
			n += 1
			Sound.play("bell", at, 0, HallData.PITCH)
		if t > 7: t = -1.0
		queue_redraw()

	func _draw() -> void:
		if t < 0 or at.y < 0: return
		var col := Color(MagicData.ELEMENTS[Foundry._d().el].c)
		for i in 3:
			var k := (t - i * 1.3) / 3.4
			if k > 0 and k < 1: draw_arc(at, 60 + k * 640, 0, TAU, 96, Color(col, (1 - k) * .5), 6 * (1 - k) + 1, true)

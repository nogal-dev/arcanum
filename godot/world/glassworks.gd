class_name Glassworks
extends Node2D
## Ilvo's glassworks (v0.102, docs/capital-soplador.md; numbers and words in GlassData): the workshops' second commission, the
## channel's. A gather of glass turns on the end of a pipe and loses its heat: your stream gives it back to the part that
## wants it (fire, lightning, steam) or calms the one that has too much (water, wind, frost); the other elements do
## nothing to glass. While all of it is at its point, Ilvo blows and it grows. Its colour says it all; so do its cracks and
## its drops, and how his breath sounds higher and higher. At the end one touch, of any element: it keeps that one, which
## will be the light of your lantern. Then you carry it upstairs.
##
## The save: Save.d.glass = {state: "" | "on" | "touch" | "lift" | "carry" | "ready" | "done", round, el, spoiled, broken}.

static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * GlassData.T
static func state() -> String: return _d().state


static func _d() -> Dictionary:
	if not Save.d.get("glass") is Dictionary: Save.d.glass = {}
	Save.d.glass.merge({"state": "", "round": 0, "el": "", "spoiled": 0, "broken": 0})
	Save.d.glass.round = int(Save.d.glass.round)
	return Save.d.glass


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	var d := _d()
	# (it doesn't leave the house in your hands)
	if d.state == "carry" and not zone.id in ["glass", "glassup"]: d.state = "lift"
	if not zone.id in ["glass", "glassup"]: return
	w = {"world": world, "zone": zone.id, "g": 0.0, "touch": -9.0, "kept": 0.0, "part": 0, "el": "", "begun": false, "turn": 0.0, "pace": 1, "pace_t": 4.0, "said": -9.0, "good": 0.0,
		"puff": 0.0, "fail": -1.0, "why": "", "bits": [], "aims": [], "way": Vector2.ZERO, "idle": -9.0, "flash": -1.0, "jingle": 0.0, "temps": []}
	_gather()
	if zone.id == "glass":
		w.body = _pipe_body(zone)
		if d.state in ["on", "touch"]: _aims()
		if d.state == "lift": _on_tray()
	if d.state == "carry":
		_on_tray()
		Grip.held = {"what": "carry", "rock": w.rock, "from": w.rock.p, "go": 0.0, "side": 0.0, "input": Vector2.ZERO, "putting": false, "spot": Vector2.ZERO, "no": "", "stick": Vector2.ZERO}
		w.rock.body.collision_layer = 0
	if zone.id == "glassup":
		var beam := Beam.new()
		beam.name = "Beam"
		zone.add_child(beam)
	var view := Glassworks.new()
	view.name = "Glassworks"
	view.z_index = 1
	zone.add_child(view)


# ---------------------------------------------------------------- the glass on the pipe

static func R() -> Dictionary: return GlassData.ROUNDS[mini(_d().round, 2)]
static func row() -> float: return GlassData.ROW * GlassData.T
## A new gather: every part at its point, and nothing happens to it until your stream first touches it.
static func _gather() -> void:
	w.temps = R().drift.map(func(_x): return 0.0)
	w.g = 0.0
	w.begun = false


## Its shape now, as something between two of GlassData.SHAPES: [length, widths], in units.
static func shape() -> Array:
	var k: float = minf(_d().round + smoothstep(0, 1, w.g), 3.0) if state() in ["", "on"] else 3.0
	var a: Array = GlassData.SHAPES[mini(int(k), 2)]
	var b: Array = GlassData.SHAPES[mini(int(k), 2) + 1]
	var u := k - mini(int(k), 2)
	return [lerpf(a[0], b[0], u) * GlassData.T, range(9).map(func(i): return lerpf(a[1][i], b[1][i], u) * GlassData.T)]


static func width(s: float, sh: Array) -> float:
	var x := clampf(s, 0, 1) * 8.0
	var i := mini(int(x), 7)
	return lerpf(sh[1][i], sh[1][i + 1], x - i)


static func part_of(s: float) -> int:
	var ends: Array = R().ends
	for i in ends.size(): if s <= ends[i]: return i
	return ends.size() - 1
static func middle(i: int) -> float: return ((R().ends[i - 1] if i > 0 else 0.0) + R().ends[i]) / 2.0


## How hot it is at a point along it: smooth from the middle of one part to the next.
static func heat_at(s: float) -> float:
	var n: int = w.temps.size()
	if s <= middle(0): return w.temps[0]
	for i in range(1, n): if s <= middle(i): return lerpf(w.temps[i - 1], w.temps[i], smoothstep(0, 1, (s - middle(i - 1)) / (middle(i) - middle(i - 1))))
	return w.temps[n - 1]


## Your stream feels for the glass with three stand-ins along it, which move with it.
static func _aims() -> void:
	for i in 3: w.aims.append(Spire._stand_in(w.world, Vector2.ZERO, .42, "glass"))
	_place_aims()
static func _place_aims() -> void:
	var sh := shape()
	for i in w.aims.size(): if is_instance_valid(w.aims[i]): w.aims[i].position = Vector2(GlassData.START * GlassData.T + sh[0] * [.2, .5, .8][i], row())
static func _end_aims() -> void:
	for e in w.aims:
		if is_instance_valid(e):
			e.hp = 0
			e.no_death = true
	w.aims = []


static func is_stand_in(e: Enemy) -> bool: return e.trouble == "glass"


static func hit(e: Enemy, el: String, form: String, way: Vector2) -> void:
	if state() == "touch":
		# any spell of yours that reaches it, held or thrown; the element of the last one is the one it keeps
		if form == "" or w.kept >= 1: return
		if el != w.el: w.kept = 0.0
		w.el = el
		w.touch = Run.time
		w.way = way
		if form != "channel": w.kept = maxf(w.kept, .55)
		return
	if state() != "on" or w.fail >= 0: return
	if form != "channel":
		if form != "": _shout("form")
		return
	# (a stream that splits or goes through touches others by the way: only the one you aim counts)
	if way == Vector2.ZERO: return
	w.way = way
	w.el = el
	if not GlassData.HEAT.has(el):
		w.idle = Run.time
		_shout("nothing")
		return
	# nothing begins until you warm it
	if not w.begun:
		if GlassData.HEAT[el][0] < 0: return _shout("cool")
		w.begun = true
		_shout("start", true)
	w.part = _aimed(e, way)
	w.touch = Run.time


## The part your aim crosses (not the first a stand-in happens to catch).
static func _aimed(e: Enemy, u: Vector2) -> int:
	return part_of(clampf((where(u, e.position).x - GlassData.START * GlassData.T) / shape()[0], 0, 1))


## Where a stream sent that way first touches the glass (or, just past it, the nearest stand-in): it is drawn to there.
static func where(u: Vector2, near: Vector2) -> Vector2:
	var sh := shape()
	for k in 75:
		var p: Vector2 = Run.P.position + u * k * 4.0
		var s: float = (p.x - GlassData.START * GlassData.T) / sh[0]
		if s > -.05 and s < 1.05 and absf(p.y - row()) < width(s, sh) * .7: return p
	return near


static func _shout(what: String, now := false) -> void:
	if not now and Run.time - w.said < 2.8: return
	w.said = Run.time
	Commission.say("glassblower", GlassData.BARKS[what][randi() % GlassData.BARKS[what].size()])


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if w.is_empty() or Run.zone == null or Run.zone.id != w.zone: return
	var d := _d()
	if w.flash >= 0: w.flash += dt
	for b in w.bits:
		b.p += b.v * dt
		b.v *= exp(-3.2 * dt)
		b.t -= dt * .55
	w.bits = w.bits.filter(func(b): return b.t > 0)
	if w.zone == "glass":
		Sound.loop("furnace", "furnace", true, lerpf(-4, -18, clampf(Run.P.position.distance_to(Vector2(10, 5.2) * GlassData.T) / 700.0, 0, 1)))
		w.turn += GlassData.TURN * lerpf(1.0, GlassData.PACES[w.pace][0], 1.0 if d.state == "on" and w.begun else 0.0) * dt * (1.0 if d.state in ["", "on", "touch"] else 0.0)
	match d.state:
		"on": _work(d, dt)
		"touch": _keep(d, dt)
		"lift": if w.has("rock") and Grip.in_hand(w.rock):
			d.state = "carry"
			Save.save()
		"carry": _carry(dt)


## The spring's water gives you your mana back while you work.
static func _drink(dt: float) -> void:
	var P := Run.P
	if P.position.distance_to(sq(GlassData.TUB)) < GlassData.TUB_FAR * GlassData.T: P.mana = minf(P.max_mana, P.mana + P.mana_back() * GlassData.TUB_MANA * dt)


## The last of it: it turns at its point, and takes your element from wherever you touch it.
static func _keep(d: Dictionary, dt: float) -> void:
	_drink(dt)
	var touched: bool = Run.time - w.touch < .22
	if touched or w.kept > .5: w.kept = minf(1, w.kept + dt / GlassData.TOUCH)
	else: w.kept = maxf(0, w.kept - dt * .5)
	if w.kept < 1: return
	var at := Vector2(GlassData.START * GlassData.T + shape()[0] / 2, row())
	d.el = w.el
	d.state = "lift"
	w.flash = 0.0
	Sound.play("hit_" + d.el, at, -12)
	for k in 4: Run.after(k * .13, func(): Sound.play("bell", at, -9, [1.8, 2.2, 2.7, 3.6][k]))
	_end_aims()
	_on_tray()
	_shout("done", true)
	Save.save()


static func _work(d: Dictionary, dt: float) -> void:
	var P := Run.P
	var at := Vector2(GlassData.START * GlassData.T, row())
	_drink(dt)
	if w.fail >= 0:
		w.fail += dt
		if w.fail > GlassData.SPOILED:
			w.fail = -1.0
			_gather()
		return
	if not w.begun: return
	# you go away: it waits for you by the fire
	if P.position.distance_to(at) > 11 * GlassData.T:
		_gather()
		return
	var r := R()
	if r.has("pace"):
		w.pace_t -= dt
		if w.pace_t <= 0:
			w.pace_t = randf_range(r.pace[0], r.pace[1])
			w.pace = (w.pace + 1 + randi() % 2) % 3
			Commission.say(turner(), GlassData.TURNER[["slow", "even", "fast"][w.pace]])
			Sound.play("creak", at, -6, [.7, 1.0, 1.4][w.pace])
	var touched: bool = Run.time - w.touch < .22
	var gives: Array = GlassData.HEAT.get(w.el, [0.0, 0.0])
	for i in w.temps.size():
		w.temps[i] -= float(r.drift[i]) * dt
		if touched and absi(i - w.part) <= 1: w.temps[i] += float(gives[0]) * float(GlassData.PACES[w.pace][1]) * (1.0 if i == w.part else float(gives[1])) * dt
	var worst := 0.0
	for t in w.temps: if absf(t) > absf(worst): worst = t
	if absf(worst) >= 1:
		_spoil("crack" if worst < 0 else "run")
		return
	if absf(worst) < GlassData.OK:
		w.alarm = false
		w.g += dt / float(r.blow)
		w.good += dt
		w.puff -= dt
		if w.puff <= 0:                             # his breath, higher as it grows
			w.puff = .85
			Sound.play("bell", at, -17, 2.2 + d.round * .5 + w.g * .5)
			if w.good > 2.5 and Run.people.get(turner(), {}).get("say_t", 0.0) <= 0: _shout("good")      # (one at a time)
	else:
		w.good = 0.0
		w.puff = .3
		if absf(worst) > .62:                       # (the first time he shouts over anything he was saying)
			_shout("cold" if worst < 0 else "hot", not w.get("alarm", false))
			w.alarm = true
	if w.g >= 1: _next(d)
	_place_aims()


static func _next(d: Dictionary) -> void:
	var at := Vector2(GlassData.START * GlassData.T + shape()[0] / 2, row())
	d.round += 1
	w.flash = 0.0
	for k in 3: Run.after(k * .12, func(): Sound.play("bell", at, -10, 2.4 + k * .6))
	if d.round < 3:
		_gather()
		w.begun = true
		w.pace = 1
		Commission.say("glassblower", GlassData.BARKS.next[d.round - 1])
		w.said = Run.time
	else:
		d.round = 3
		d.state = "touch"
		w.temps = R().drift.map(func(_x): return 0.0)
		w.kept = 0.0
		w.pace = 1
		if Run.people.has(turner()): Run.people[turner()].say_t = 0.0      # (nobody talks over this)
		_shout("touch", true)
	Save.save()


## Cold, it cracks; hot, it runs. A new gather, and the same time over again.
static func _spoil(why: String) -> void:
	var sh := shape()
	_d().spoiled += 1
	w.fail = 0.0
	w.why = why
	var at := Vector2(GlassData.START * GlassData.T, row())
	Sound.play("hit_frost" if why == "crack" else "hit_steam", at + Vector2(sh[0] / 2, 0))
	for k in 26:
		var s := randf()
		_bit(at + Vector2(s * sh[0], randf_range(-1, 1) * width(s, sh)), Vector2.from_angle(randf() * TAU) * randf_range(20, 110), Color("#b9462a") if why == "crack" else Color("#ffdf9a"), why == "crack")
	_shout(why, true)
	Save.save()


static func _bit(p: Vector2, v: Vector2, c: Color, shard: bool) -> void:
	w.bits.append({"p": p, "v": v, "c": c, "t": 1.0, "r": randf_range(3, 8), "a": randf() * TAU, "shard": shard})


# ---------------------------------------------------------------- in your hands

static func _on_tray() -> void:
	w.rock = Grip.add_rock(sq(GlassData.TRAY) + Vector2(0, 12), 15.0, 1)
	w.rock.merge({"draw": func(ci: CanvasItem, p: Vector2, size: float): if Grip.in_hand(w.rock): glass(ci, p, 74.0 * size, _d().el, Run.time, (Run.P.aim - Run.P.position).angle() + PI / 2), "place": _place, "dropped": _dropped, "delicate": true,
		"prompt": func() -> String: return GlassData.HERE if _by_window() else ""})


static func _by_window() -> bool: return w.get("zone", "") == "glassup" and Run.P.position.distance_to(sq(GlassData.WINDOW)) < GlassData.PLACE


## The interact button with it in your hands: only the window will do.
static func _place() -> void:
	if not _by_window():
		Run.txt(Run.P.x, Run.P.y - 60, T(GlassData.NOT_HERE), "#ffd9a8")
		return
	Grip.held = {}
	Grip.drop_rock(w.rock)
	w.erase("rock")
	_d().state = "ready"
	w.flash = 0.0
	for k in 4: Run.after(k * .16, func(): Sound.play("bell", sq(GlassData.WINDOW), -8, [1.8, 2.2, 2.7, 3.6][k]))
	Sound.play("hit_" + _d().el, sq(GlassData.WINDOW), -16)
	Commission.ready(GlassData.QUEST)


static func _carry(dt: float) -> void:
	if not Run.P.running: return
	w.jingle -= dt
	if w.jingle > 0: return
	w.jingle = .3
	Sound.play("bell", Run.P.position, -16, randf_range(3.0, 4.2))
	_shout("run_")


## A dash, or a blow: it falls. He always blows two.
static func _dropped() -> void:
	var d := _d()
	var P := Run.P
	d.broken += 1
	d.state = "lift"
	w.erase("rock")
	Sound.play("hit_frost", P.position)
	var c := Color(MagicData.ELEMENTS[d.el].c).lightened(.3)
	for k in 22: _bit(P.position, Vector2.from_angle(randf() * TAU) * randf_range(40, 230), c, true)
	if w.zone == "glass":
		_on_tray()
		_shout("drop" if d.broken == 1 else "drop_more", true)
	else: Run.txt(P.x, P.y - 60, T(GlassData.BARKS.drop[0]), "#ffd9a8", true)
	Save.save()


# ---------------------------------------------------------------- the talk

static func now() -> String: return GlassData.NOW.get(state(), Quests.def(GlassData.QUEST).desc)
static func turner() -> String: return "glass_girl" if Commission.absent("urchin", Run.zone) else "urchin"


## Where they stand while there is work: Ilvo at the end of the pipe, whoever turns it by its middle.
static func home(id: String) -> Variant:
	if w.is_empty() or w.zone != "glass" or not state() in ["on", "touch"]: return null
	if id == "glassblower": return Vector2((GlassData.PIPE - .42) * GlassData.T, row())
	if id == turner(): return Vector2(TRESTLES[0] * GlassData.T + 38, row() + 19)
	return null


## And which way they look while they are at it: his mouth to the pipe, the other's hands on it.
static func facing(id: String) -> Variant: return null if home(id) == null else 0.0 if id == "glassblower" else -PI / 2


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var bye := [{"label": T("Farewell"), "fn": close}]
	if Run.zone == null: return {}
	if id == "urchin": People.add("urchin", "nit:sweeps" if Run.zone.id == "foundry" else "nit:glass") if Run.zone.id in ["foundry", "glass"] else null
	if id == "urchin" and Run.zone.id == "foundry": return Quests._say(n, T(GlassData.NIT_SWEEPS[0]), [{"label": T("Leave"), "fn": close}])
	if Run.zone.id != "glass": return {}
	if id == "urchin": return Quests._say(n, T(GlassData.NIT[floori(Run.rand() * 3) % 3]), bye)
	if id != "glassblower": return {}
	var d := _d()
	if Karma.hostile("workshops"): return Quests._say(n, T(GlassData.COLD), [{"label": T("Leave"), "fn": close}])
	var take := {"label": T(GlassData.TAKE), "fn": func():
		begin()
		close.call()}
	match d.state:
		"":
			if not Rules.unlocked("channel"): return Quests._say(n, T(GlassData.NEED), bye)
			if not GlassData.HEAT.keys().any(func(el): return GlassData.HEAT[el][0] > 0 and Rules.unlocked(el)): return Quests._say(n, T(GlassData.NEED_HEAT), bye)
			return Quests._say(n, T(GlassData.ASK), [take, {"label": T(GlassData.HOW), "fn": func():
				Run.dialog_next = Quests._say(n, T(GlassData.TOLD), [take, {"label": T("Not now"), "fn": close}])
				reopen.call()}, {"label": T("Not now"), "fn": close}])
		"on": return Quests._say(n, T(GlassData.WORKING), [{"label": T("On my way"), "fn": close}, {"label": T(GlassData.HOW), "fn": func():
			Run.dialog_next = Quests._say(n, T(GlassData.TOLD), [{"label": T("On my way"), "fn": close}])
			reopen.call()}])
		"touch": return Quests._say(n, T(GlassData.TOUCH_ASK), [{"label": T("On my way"), "fn": close}])
		"lift", "carry": return Quests._say(n, T(GlassData.LIFT_ASK), [{"label": T("On my way"), "fn": close}])
		"ready": return Quests._say(n, T(GlassData.DONE_ASK).format({"voice": T(GlassData.VOICE[d.el])}), [{"label": T(GlassData.LEARN).format({"xp": Quests.def(GlassData.QUEST).xp}), "fn": func():
			d.state = "done"
			Commission.finish(GlassData.QUEST, "channel", GlassData.LEARNED)
			close.call()}])
		"done": return Quests._say(n, Commission.chat(id, GlassData.AFTER), bye)
	return {}


static func begin() -> void:
	_d().state = "on"
	_d().round = 0
	_gather()
	_aims()
	Commission.start(GlassData.QUEST)
	_shout("start", true)


# ---------------------------------------------------------------- how it looks

const INK := Color("#15131a")
const TRESTLES := [6.35, 7.95]

static func _pipe_body(zone: Zone) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	for q in [[GlassData.PIPE, GlassData.START, .4], [GlassData.START, GlassData.START + 2.3, 1.1]]:
		var c := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(q[1] - q[0], q[2]) * GlassData.T
		c.shape = r
		c.position = Vector2((q[0] + q[1]) / 2, 0) * GlassData.T
		b.add_child(c)
	b.position.y = GlassData.ROW * GlassData.T
	zone.add_child(b)
	return b


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if Glassworks.w.is_empty() or get_parent().is_queued_for_deletion(): return
	if Glassworks.w.zone == "glassup": _upstairs()
	else: _shop()
	for b in Glassworks.w.bits:
		var c := Color(b.c, minf(1, b.t * 2))
		if b.shard:
			var pts := PackedVector2Array()
			for i in 3: pts.append(b.p + Vector2.from_angle(b.a + i * 2.1) * b.r * (1.0 if i else 1.7))
			draw_colored_polygon(pts, c)
			pts.append(pts[0])
			draw_polyline(pts, Color(INK, c.a * .8), 1.2, true)
		else:
			draw_circle(b.p, b.r + 2, Color(.8, .4, .1, c.a))
			draw_circle(b.p, b.r, c)


func _shop() -> void:
	var W := Glassworks.w
	var TT := GlassData.T
	var d := Glassworks._d()
	var y := Glassworks.row()
	# the furnace's glow
	for k in 5:
		var pts := PackedVector2Array()                # (it stops at the walls)
		for i in 48: pts.append((Vector2(10, 5.2) + Vector2.from_angle(i * TAU / 48) * (2.3 + k * .7)).clamp(Vector2(3.1, 3.1), Vector2(16.9, 17.9)) * TT)
		draw_colored_polygon(pts, Color(1, .52, .18, .03 + .006 * sin(Run.time * 5 + k)))
	_tray(d)
	var a := Vector2(GlassData.PIPE * TT, y)
	var b := Vector2(GlassData.START * TT + 4, y)
	draw_line(a + Vector2(5, 10), b + Vector2(5, 10), Color(0, 0, 0, .28), 9)
	for x in TRESTLES:
		var r := Rect2(x * TT - 13, y - 21, 26, 42)
		draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0, 0, 0, .3))
		draw_rect(r.grow(2), INK)
		draw_rect(r, Color("#6b4a2c"))
		draw_rect(Rect2(r.position, Vector2(6, r.size.y)), Color("#8a6238"))
		draw_rect(Rect2(r.position.x + 3, y - 11, 20, 22), INK)
		draw_rect(Rect2(r.position.x + 4.5, y - 9.5, 17, 19), Color("#4a4c54"))
	# the pipe (it stays on its trestles when the glass is off it)
	draw_line(a, b, INK, 9)
	draw_line(a, b, Color("#8f929c"), 5.4)
	draw_line(a + Vector2(0, -1.4), b + Vector2(0, -1.4), Color("#d9dbe2"), 1.5)
	draw_line(a, a + Vector2(20, 0), INK, 11)
	draw_line(a + Vector2(1.5, 0), a + Vector2(18.5, 0), Color("#a87a34"), 7.5)
	for k in 5:                                         # marks that go round with it
		var th: float = W.turn + k * TAU / 5
		if sin(th) > 0: draw_circle(Vector2(lerpf(a.x + 34, b.x - 12, k / 4.0), y + cos(th) * 2.6), 1.3, INK)
	Commission.arms(self, Glassworks.turner(), 18.5, Color("#a59674") if Glassworks.turner() == "urchin" else Color("#3f6fae"), sin(W.turn) * 2.6)
	if d.state in ["", "on", "touch"]: _piece(y, d)
	# the spring's water goes to you while you work
	if d.state in ["on", "touch"] and Run.P != null and Run.P.mana < Run.P.max_mana - 1 and Run.P.position.distance_to(Glassworks.sq(GlassData.TUB)) < GlassData.TUB_FAR * TT:
		for k in 7:
			var h := fmod(Run.time * .7 + k / 7.0, 1.0)
			var from := Glassworks.sq(GlassData.TUB)
			var p := from.lerp(Run.P.position, h) + (Run.P.position - from).orthogonal().normalized() * sin(h * PI) * 22 * (1 if k % 2 else -1)
			draw_circle(p, 2.6, Color(.55, .8, 1, .7 * sin(h * PI)))


static func colour(t: float) -> Color:
	var stops := [[-1.0, Color("#3b120f")], [-.62, Color("#7a1f14")], [-.42, Color("#c9421a")], [0.0, Color("#ff8a28")], [.42, Color("#ffc65a")], [.68, Color("#ffeeb0")], [1.0, Color("#ffffff")]]
	for i in range(1, stops.size()): if t <= stops[i][0]: return (stops[i - 1][1] as Color).lerp(stops[i][1], clampf((t - stops[i - 1][0]) / (stops[i][0] - stops[i - 1][0]), 0, 1))
	return Color.WHITE


## The glass on the pipe, turning, coloured by its heat all along.
func _piece(y: float, d: Dictionary) -> void:
	var W := Glassworks.w
	if W.fail >= 0 and W.fail < GlassData.SPOILED * .6: return
	var sh := Glassworks.shape()
	var grow := 1.0 if W.fail < 0 else smoothstep(GlassData.SPOILED * .6, GlassData.SPOILED, W.fail)
	var x0: float = GlassData.START * GlassData.T
	var L: float = sh[0] * grow
	const N := 40
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	var cols := PackedColorArray()
	for i in N + 1:
		var s := float(i) / N
		var t := Glassworks.heat_at(s)
		# hot, it sags and shakes; cold, it holds still
		var r: float = Glassworks.width(s, sh) * grow * (1 + maxf(0, t - .3) * (.16 + .13 * sin(Run.time * 9 + s * 11)))
		if s > .94: r *= sqrt(maxf(.05, 1 - pow((s - .94) / .06, 2)))
		top.append(Vector2(x0 + s * L, y - r))
		low.append(Vector2(x0 + s * L, y + r))
		cols.append(Glassworks.colour(t) if d.state != "touch" or W.kept <= 0 else Glassworks.colour(t).lerp(Color(MagicData.ELEMENTS[W.el].c).lightened(.12), smoothstep(0, 1, W.kept)))
	# its light on the floor, and its shadow
	var mid := Vector2(x0 + L * .55, y)
	for k in 5: draw_circle(mid, L * (.45 + k * .16) + 12, Color(cols[N / 2], .05))
	var out := top.duplicate()
	var back := low.duplicate()
	back.reverse()
	out.append_array(back)
	var dark := PackedVector2Array()
	for p in out: dark.append(p + Vector2(5, 9))
	draw_colored_polygon(dark, Color(0, 0, 0, .28))
	# three layers: its edge, its body, and the light along its back
	for layer in [[1.0, .34, 0.0], [.84, 0.0, -.03], [.46, -.32, -.2]]:
		for i in N:
			var ra: float = (low[i].y - y) * layer[0]
			var rb: float = (low[i + 1].y - y) * layer[0]
			var oa: float = (low[i].y - y) * layer[2]
			var ob: float = (low[i + 1].y - y) * layer[2]
			var ca := cols[i].darkened(layer[1]) if layer[1] >= 0 else cols[i].lightened(-layer[1])
			var cb := cols[i + 1].darkened(layer[1]) if layer[1] >= 0 else cols[i + 1].lightened(-layer[1])
			if ra + rb < .5: continue
			draw_polygon(PackedVector2Array([Vector2(top[i].x, y + oa - ra), Vector2(top[i + 1].x, y + ob - rb), Vector2(top[i + 1].x, y + ob + rb), Vector2(top[i].x, y + oa + ra)]), PackedColorArray([ca, cb, cb, ca]))
	# streaks that go round with the pipe
	for k in 7:
		var th: float = W.turn + k * TAU / 7
		if sin(th) <= .05: continue
		var pts := PackedVector2Array()
		for i in range(3, N - 1): pts.append(Vector2(top[i].x, y + (low[i].y - y) * .93 * cos(th + i * .012)))
		draw_polyline(pts, Color(1, 1, .92, .3 * sin(th)), 2.2, true)
	# your element, taking hold of it
	if d.state == "touch" and W.kept > 0:
		var map := func(u: float, v: float) -> Vector2: return Vector2(x0 + clampf(v, .04, .97) * L, y + (u - .5) * 1.7 * Glassworks.width(v, sh))
		Glassworks.pattern(self, W.el, map, .5, Color(Color(MagicData.ELEMENTS[W.el].c).lightened(.6), .9 * W.kept), Run.time)
	# cold: it cracks from the edges in. Hot: it drops
	for i in W.temps.size():
		var t: float = W.temps[i]
		var a: float = R().ends[i - 1] if i > 0 else 0.0
		var b: float = R().ends[i]
		if t < -GlassData.OK:
			var k := (-t - GlassData.OK) / (1 - GlassData.OK)
			for c in 5:
				if c / 5.0 > k: continue
				var s := lerpf(a, b, fmod(.17 + c * .618, 1.0))
				var side := -1.0 if c % 2 else 1.0
				var r := Glassworks.width(s, sh)
				var pts := PackedVector2Array()
				for q in 5: pts.append(Vector2(x0 + s * L + (q % 2 * 2 - 1) * 4.0 + q * 2, y + side * r * (1 - q / 4.0 * clampf(k * 1.4, .3, 1))))
				draw_polyline(pts, INK, 3.6, true)
				draw_polyline(pts, Color("#ffe9d2"), 1.5, true)
		elif t > GlassData.OK:
			var k := (t - GlassData.OK) / (1 - GlassData.OK)
			for c in 6:
				var h := fmod(Run.time * (.5 + .4 * k) + c * .37, 1.0)
				var s := lerpf(a, b, fmod(.1 + c * .618, 1.0))
				var side := -1.0 if c % 2 else 1.0
				var p := Vector2(x0 + s * L, y + side * (Glassworks.width(s, sh) + h * 26))
				draw_line(Vector2(p.x, y + side * Glassworks.width(s, sh) * .9), p, Color(1, .9, .62, minf(1, k * 2) * (1 - h)), 2 + 4 * k * (1 - h), true)
				draw_circle(p, (4 + 6 * k) * (1 - h * .4) + 1.8, Color(.75, .36, .1, minf(1, k * 1.6) * (1 - h)))
				draw_circle(p, (4 + 6 * k) * (1 - h * .4), Color(1, .93, .7, minf(1, k * 2.4) * (1 - h)))
	out.append(out[0])
	draw_polyline(out, INK, 2.8, true)
	# the wall of the bubble, seen through it
	var wall := PackedVector2Array()
	for i in range(4, N - 2): wall.append(Vector2(top[i].x, y + (top[i].y - y) * .74))
	for i in range(N - 3, 3, -1): wall.append(Vector2(top[i].x, y + (low[i].y - y) * .74))
	wall.append(wall[0])
	draw_polyline(wall, Color(1, .97, .85, .42), 1.8, true)
	# round each part, how it is: gold, he can blow; blue, it wants heat; white, it has too much
	if d.state == "on" and W.begun and W.fail < 0:
		for p in W.temps.size():
			var t: float = W.temps[p]
			var i0 := int((R().ends[p - 1] if p > 0 else 0.0) * N) + (1 if p > 0 else 0)
			var i1 := int(R().ends[p] * N) - (1 if p < W.temps.size() - 1 else 0)
			var bad := smoothstep(GlassData.OK * .8, GlassData.OK * 1.25, absf(t))
			var c := Color(1, .85, .42, .75).lerp(Color("#7cc4ff") if t < 0 else Color("#fffbe6"), bad)
			var far := 7 + bad * (3 + 3 * sin(Run.time * 13))
			for side in [top, low]:
				var pts := PackedVector2Array()
				for i in range(i0, i1 + 1): pts.append(side[i] + Vector2(0, signf(side[i].y - y) * far))
				draw_polyline(pts, Color(INK, .5 * c.a), 5 + bad * 3, true)
				draw_polyline(pts, c, 2.4 + bad * 2.4, true)
	if d.state in ["on", "touch"] and Run.time - maxf(W.touch, W.idle) < .12 and W.way != Vector2.ZERO:      # where your stream touches it
		var q := Glassworks.where(W.way, mid)
		var e := Color(MagicData.ELEMENTS[W.el].c).lightened(.3)
		var works: bool = d.state == "touch" or GlassData.HEAT.has(W.el)
		for k in 4 if works else 1: draw_circle(q, 6 + k * 5 + 2 * sin(Run.time * 30), Color(e, .34 - k * .07))
		if works: draw_circle(q, 4, Color(1, 1, 1, .9))
		else:                                           # it slides off, and that is all
			for k in 5:
				var h := fmod(Run.time * 2.4 + k * .2, 1.0)
				draw_circle(q + Vector2.from_angle(W.way.angle() + PI + (k - 2) * .7) * (6 + h * 26), 3.4 * (1 - h) + .6, Color(e, .7 * (1 - h)))
	if W.flash >= 0 and W.flash < .7: draw_arc(mid, 30 + W.flash * 190, 0, TAU, 64, Color(1, .9, .6, 1 - W.flash / .7), 4, true)


## The tray of ashes, with the pieces that wait on it.
func _tray(d: Dictionary) -> void:
	var c := Glassworks.sq(GlassData.TRAY)
	var r := Rect2(c - Vector2(43, 33), Vector2(86, 66))
	draw_rect(Rect2(r.position + Vector2(5, 7), r.size), Color(0, 0, 0, .3))
	draw_rect(r.grow(2.4), INK)
	draw_rect(r, Color("#5a5c66"))
	draw_rect(r.grow(-4), INK)
	draw_rect(r.grow(-5.5), Color("#8d867c"))
	for k in 26: draw_circle(c + Vector2((Effects.hh(k * 3.1) - .5) * 70, (Effects.hh(k * 7.7 + 2) - .5) * 50), 1.2 + k % 3, Color("#a59d92") if k % 2 else Color("#746d64"))
	# (he blew two: one is always here until you take it, and the other until one breaks)
	if d.el == "": return
	if d.state in ["lift", "carry", "ready"] and d.broken == 0: Glassworks.glass(self, c + Vector2(0, -14), 64, d.el, Run.time, .07)
	if d.state == "lift": Glassworks.glass(self, c + Vector2(0, 15 if d.broken == 0 else 2), 64, d.el, Run.time, PI - .05)


## Upstairs, by the window: its cradle, and your glass with the light through it (the light itself is Beam, over the floor).
func _upstairs() -> void:
	var c := Glassworks.sq(GlassData.WINDOW)
	var d := Glassworks._d()
	# (its colour on the boards, under the light itself: light alone turns blue to grey on brown wood)
	if d.state in ["ready", "done"] and d.el != "":
		var k := 1.0 if Glassworks.w.flash < 0 else smoothstep(0, 1.6, Glassworks.w.flash)
		for i in 2: Beam.cone(self, c + Vector2(0, 4), 30 - i * 6, c + Vector2(0, 380), 72 - i * 14, Color(MagicData.ELEMENTS[d.el].c), .2 * k, 0)
	draw_circle(c + Vector2(5, 8), 34, Color(0, 0, 0, .3))
	draw_circle(c, 34, INK)
	draw_circle(c, 31.5, Color("#7a4f2c"))
	draw_circle(c, 27, Color("#96653a"))
	for k in 3: draw_arc(c, 8 + k * 7, .4 + k, 3.4 + k, 20, Color("#6b4526"), 1.3, true)
	for s in [-1, 1]:                                  # two notched rests, for something that rolls
		var q := Rect2(c.x + s * 13 - 4, c.y - 17, 8, 34)
		draw_rect(q.grow(1.8), INK)
		draw_rect(q, Color("#5b4028"))
	if d.state in ["ready", "done"] and d.el != "": Glassworks.glass(self, c, 66, d.el, Run.time, 0.0)


## The lantern's glass, lying on its side as it left the pipe: a collar, the belly and the mouth, clear, with your element in it.
static func glass(ci: CanvasItem, p: Vector2, long: float, el: String, t: float, turn := 0.0) -> void:
	var c := Color(MagicData.ELEMENTS[el].c).lightened(.12) if el != "" else Color("#cfe6ea")
	var k := long / 100.0
	var rs := [15, 15, 17, 28, 36, 38, 34, 25, 23]
	var base := Transform2D(turn, p)
	var ring := func(f: float, off := Vector2.ZERO) -> PackedVector2Array:
		var up := PackedVector2Array()
		var dn := PackedVector2Array()
		for i in 25:
			var x := i / 24.0 * 8.0
			var j := mini(int(x), 7)
			var r: float = lerpf(rs[j], rs[j + 1], smoothstep(0, 1, x - j)) * f * k
			up.append(base * (Vector2((i / 24.0 - .5) * long * lerpf(1, f, .5), -r) + off))
			dn.append(base * (Vector2((i / 24.0 - .5) * long * lerpf(1, f, .5), r) + off))
		dn.reverse()
		up.append_array(dn)
		return up
	var out: PackedVector2Array = ring.call(1.0)
	var dark := PackedVector2Array()
	for q in out: dark.append(q + Vector2(4, 6) * k * 1.6)
	ci.draw_colored_polygon(dark, Color(0, 0, 0, .26))
	ci.draw_colored_polygon(out, Color(c.darkened(.22), .92))
	ci.draw_colored_polygon(ring.call(.8), Color(c, .9))
	ci.draw_colored_polygon(ring.call(.52, Vector2(0, -7 * k)), Color(c.lightened(.3), .8))
	pattern(ci, el, func(u: float, v: float) -> Vector2:
		var x := clampf(v, .06, .94) * 8.0
		var j := mini(int(x), 7)
		return base * Vector2((x / 8.0 - .5) * long, (u - .5) * 1.7 * lerpf(rs[j], rs[j + 1], x - j) * k), k * .55, Color(c.lightened(.6), .85), t)
	out.append(out[0])
	ci.draw_polyline(out, INK, 2.4, true)
	# its brass collar, its mouth, and the light along its back
	for q in [[-.5, 15, 5.0, Color("#c99a45")], [.5, 23, 3.4, c.lightened(.5)]]:
		var a: Vector2 = base * Vector2(q[0] * long, -(q[1] + 1.5) * k)
		var b: Vector2 = base * Vector2(q[0] * long, (q[1] + 1.5) * k)
		ci.draw_line(a, b, INK, (q[2] + 4) * maxf(.6, k * 1.6), true)
		ci.draw_line(a, b, q[3], q[2] * maxf(.6, k * 1.6), true)
	var shine := PackedVector2Array()
	for i in range(8, 20): shine.append(base * Vector2((i / 24.0 - .5) * long, -lerpf(rs[int(i / 3.0)], rs[mini(8, int(i / 3.0) + 1)], fmod(i / 3.0, 1.0)) * .62 * k))
	ci.draw_polyline(shine, Color(1, 1, 1, .85), maxf(1.4, 4.4 * k), true)


## The light through the window: pale until it meets your glass, and after it, your element's.
class Beam extends Node2D:
	func _ready() -> void:
		z_index = 0
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if Glassworks.w.is_empty(): return
		var c := Glassworks.sq(GlassData.WINDOW)
		var d := Glassworks._d()
		var there: bool = d.state in ["ready", "done"] and d.el != ""
		var k := 1.0 if Glassworks.w.flash < 0 or not there else smoothstep(0, 1.6, Glassworks.w.flash)
		var sun := Color("#ffedc4")
		var col := Color(MagicData.ELEMENTS[d.el].c) if there else sun
		var wall := c + Vector2(0, -46)
		_cone(wall, 24, c, 29, sun, .15, .15)
		var from := c + Vector2(0, 4)
		var breath := 1.0 + .06 * sin(Run.time * .7)
		if not there:
			_cone(from, 26, from + Vector2(0, 250), 44, sun, .11, 0)
			return
		_cone(from, 26, from + Vector2(0, 250), 44, sun, .11 * (1 - k), 0)
		for i in 4: _cone(from, 30 - i * 5, from + Vector2(0, 390), 74 - i * 10, col, .085 * k * breath, 0)
		var map := func(u: float, v: float) -> Vector2: return from + Vector2((clampf(u, .06, .94) - .5) * 2 * lerpf(25, 60, v), v * 365)
		Glassworks.pattern(self, d.el, map, 1.0, Color(col.lightened(.25), .42 * k * breath), Run.time, true)
		for i in 14: draw_circle(c, 14 + i * 4.5, Color(col, .02 * k))
		if Glassworks.w.flash >= 0 and Glassworks.w.flash < 1.2: draw_arc(c, 20 + Glassworks.w.flash * 260, 0, TAU, 72, Color(col, 1 - Glassworks.w.flash / 1.2), 5, true)

	## A band of light that widens and fades, soft at its sides.
	func _cone(a: Vector2, ra: float, b: Vector2, rb: float, c: Color, from: float, to: float) -> void: Beam.cone(self, a, ra, b, rb, c, from, to)
	static func cone(ci: CanvasItem, a: Vector2, ra: float, b: Vector2, rb: float, c: Color, from: float, to: float) -> void:
		var side := Color(c, 0)
		for s in [-1, 1]:
			ci.draw_polygon(PackedVector2Array([a, a + Vector2(s * ra * .7, 0), b + Vector2(s * rb * .7, 0), b]), PackedColorArray([Color(c, from), Color(c, from), Color(c, to), Color(c, to)]))
			ci.draw_polygon(PackedVector2Array([a + Vector2(s * ra * .7, 0), a + Vector2(s * ra, 0), b + Vector2(s * rb, 0), b + Vector2(s * rb * .7, 0)]), PackedColorArray([Color(c, from), side, side, Color(c, to)]))


## What each element leaves in the glass, on any surface: map(u, v), both 0 to 1, says where it falls. fades: as light does,
## weaker the farther it goes (v).
static func pattern(ci: CanvasItem, el: String, map: Callable, k: float, c: Color, t: float, fades := false) -> void:
	var tone := func(v: float) -> Color: return Color(c, c.a * (1 - v * .9)) if fades else c
	var line := func(f: Callable, width: float, n := 14) -> void:
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		for i in n + 1:
			var q: Vector2 = f.call(float(i) / n)
			pts.append(map.call(q.x, clampf(q.y, .02, .98)))
			cols.append(tone.call(clampf(q.y, 0, 1)))
		ci.draw_polyline_colors(pts, cols, maxf(1, width * k), true)
	var dot := func(u: float, v: float, r: float, a := 1.0) -> void:
		var q: Color = tone.call(v)
		ci.draw_circle(map.call(u, v), r, Color(q, q.a * a))
	match el:
		"fire":
			for i in 5: line.call(func(s: float) -> Vector2: return Vector2(.14 + i * .18 + .06 * sin(s * 8 + i * 2 + t * 1.3) * (1.2 - s), s * (.72 + .24 * sin(i * 3.0))), 6 - i % 2 * 2)
		"water":
			for i in 8: line.call(func(s: float) -> Vector2: return Vector2(s, .06 + i * .125 + .022 * sin(s * 11 + i * 1.7 + t * 1.1) + .012 * sin(s * 23 - t)), 3.4 - i % 2, 22)
		"frost":                                        # crackle: a net of crooked cells
			var at := func(i: int, j: int) -> Vector2: return Vector2((i + (.5 if j % 2 else 0.0) + (Effects.hh(i * 7.3 + j * 3.1) - .5) * .7) / 5.0, (j + (Effects.hh(i * 2.9 + j * 8.7) - .5) * .7) / 8.0)
			for j in 9: for i in 6:
				for to in [[i + 1, j], [i + j % 2, j + 1]]:
					if to[0] > 5 or to[1] > 8 or Effects.hh(i * 13.7 + j * 5.9 + to[1]) < .22: continue
					line.call(func(s: float) -> Vector2: return (at.call(i, j) as Vector2).lerp(at.call(to[0], to[1]), s), 2.0, 1)
		"wind":
			for i in 16:
				var v := fmod(i / 16.0 + t * .012, 1.0)
				var q: Color = tone.call(v)
				var r := (4 + Effects.hh(i * 3.3) * 13) * k
				ci.draw_arc(map.call(Effects.hh(i * 5.3 + 1) * .8 + .1, v), r, 0, TAU, 18, q, maxf(1, 2 * k), true)
				ci.draw_circle(map.call(Effects.hh(i * 5.3 + 1) * .8 + .1, v) + Vector2(-.35, -.35) * r, r * .16, q)
		"lightning":
			line.call(func(s: float) -> Vector2: return Vector2(.5 + .1 * sin(s * 31) * (.4 + s), s), 5, 13)
			for i in 6: line.call(func(s: float) -> Vector2: return Vector2(.5 + (1 if i % 2 else -1) * s * .4 + .035 * sin(s * 26), .12 + i * .13 + s * .15), 2.6, 7)
		"steam":
			for i in 12: dot.call(.15 + Effects.hh(i * 4.7 + 2) * .7, .05 + i / 12.0 * .85, (16 + 9 * Effects.hh(i * 2.3) + 3 * sin(t * .8 + i)) * k, .36)
		"earth":                                        # layers, as in a cut bank, with gold in them
			for i in 4: line.call(func(s: float) -> Vector2: return Vector2(s, .16 + i * .22 + .04 * sin(s * 5 + i * 2.2)), 7 - i, 16)
			for i in 26: dot.call(.08 + Effects.hh(i * 3.9 + 7) * .84, .05 + i / 26.0 * .9, (2.4 + i % 3 * 1.6) * k, .7 + .3 * sin(t * 1.7 + i * 2))
		"sand":                                         # ripples made of grains
			for i in 9: for q in 17:
				var u := .06 + q / 16.0 * .88
				dot.call(u, .06 + i * .108 + .03 * sin(u * 7 + i * .9) + .008 * Effects.hh(i * 5.1 + q), (1.3 + Effects.hh(q * 3.7 + i) * 1.3) * k + .25)
		"plant":
			line.call(func(s: float) -> Vector2: return Vector2(.5 + .1 * sin(s * 5), s), 5)
			for i in 8:
				var side := 1.0 if i % 2 else -1.0
				var v := .08 + i * .11
				var o := Vector2(.5 + .1 * sin(v * 5), v)
				var pts := PackedVector2Array()
				for q in 9:                             # a leaf: out along one edge, back along the other
					var s := q / 8.0
					var w_ := sin(s * PI) * (.05 if q <= 8 else 0.0)
					pts.append(map.call(o.x + side * s * .32, clampf(o.y + s * .07 - w_, .02, .98)))
				for q in range(7, 0, -1):
					var s := q / 8.0
					pts.append(map.call(o.x + side * s * .32, clampf(o.y + s * .07 + sin(s * PI) * .035, .02, .98)))
				var a: Color = tone.call(v)
				ci.draw_colored_polygon(pts, Color(a, a.a * .7))
		"steel":
			for i in 6: line.call(func(s: float) -> Vector2: return Vector2(.1 + i * .16, s), 3.4, 6)
			for i in 4: line.call(func(s: float) -> Vector2: return Vector2(s, .14 + i * .24), 2.4, 1)

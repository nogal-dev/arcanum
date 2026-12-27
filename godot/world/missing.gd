class_name Missing
extends Node2D
## "One is missing" (v0.157; places and numbers in MissingData, words in MissingWords, who says what in MissingTalk): Rimewater's third quest.
## They don't add up: Ragna has sawn out a block with Torvald in it, thinking he was dead, and it is on its way to a cellar in the capital. You
## catch the sled on the river and bring the block back over the ice. In the open it melts; each beat covers him again; and the ice opens in
## places between one beat and the next.
##
## Save.d.missing: state "" / "told" / "found" (the cut) / "race" / "push" / "home" / "out" / "woken" / "done"; how: "won" (Ragna is with you) /
## "forced" (she has gone, or you never asked her); her: Sunniva knows whose scarf it is; light: what he has left; end "" / "alive" / "dead" /
## "sold" / "let" / "late"; said: what you told Sunniva, if he was taken away; at, coat: where the block is, and its ice.

## {zone, pt: the beat's clock a frame ago, rest: seconds before Leif calls, sled: how far along it has gone, v: the block's speed, body, e: what
## spells touch, thing: for your hands, wet, bare: seconds with his face out, pail, lead: opened since the last beat, t, said}
static var w := {}
static var _full = null
static var _tex := {}      # (held here: a picture nobody keeps is let go before it is drawn)
static var live: Missing = null
var _words: Node2D
var _up: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * MissingData.T
static func _is() -> bool: return Save.d.get("missing") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("missing")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.missing = {}
	Save.d.missing.merge({"state": "", "how": "", "her": false, "knew": false, "light": MissingData.LIGHT, "end": "", "said": "", "at": [], "coat": 1.0})
	_full = Save.d.missing
	return Save.d.missing
static func state() -> String: return Save.d.missing.get("state", "") if _is() else ""
static func end() -> String: return Save.d.missing.get("end", "") if _is() else ""
static func how() -> String: return Save.d.missing.get("how", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func open() -> bool: return Thaw.state() == "done" and not Karma.hostile(MissingData.ZONE)
static func calls() -> bool: return on() and state() == "" and open() and w.rest <= 0
## The block, out on the ice or on the shore.
static func block() -> Vector2: return sq(_d().at) if _d().at.size() == 2 else sq(MissingData.SLED[0])
static func helped() -> bool: return how() == "won"


static func absent(id: String, _zone = null) -> bool:
	if id == "torvald": return not (end() == "alive" and state() in ["woken", "done"])
	# (they threw her out, or she went)
	return id == "ragna" and (how() == "forced" or _is() and _d().said in ["let", "late"])


static func home(id: String) -> Variant:
	if not on(): return null
	match state():
		"": return sq(MissingData.LEIF) if id == "leif" and calls() else null
		"found": return sq(MissingData.SUNNIVA_COMES) if id == "sunniva" and _d().her else null
		"push", "home", "out", "woken":
			if id == "torvald": return sq(MissingData.STANDS)
			return sq(MissingData.ROUND[id]) if MissingData.ROUND.has(id) else null
	return sq(MissingData.TORVALD) if id == "torvald" else null
static func hurry(id: String) -> bool: return on() and MissingData.ROUND.has(id) and (state() in ["found", "race", "push", "home", "out", "woken"] or calls())


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	live = null
	if zone.id != MissingData.ZONE or not zone.map.has("pulse"): return
	w = {"world": world, "zone": zone, "pt": 0.0, "rest": 0.0 if open() else MissingData.REST, "sled": 0.0, "v": Vector2.ZERO, "body": null, "e": null, "thing": {}, "wet": 0.0, "bare": 0.0, "pail": 0.0, "lead": false, "creak": false, "t": 0.0, "said": -1, "say_at": -9.0}
	live = Missing.new()
	live.name = "Missing"
	zone.add_child(live)
	if state() == "out": _d().state = "home"
	if state() in ["push", "home"]: _place()


func _ready() -> void:
	z_index = 1
	Shade.join(self)
	_up = Node2D.new()
	_up.z_index = 1
	Shade.join(_up)
	_up.draw.connect(_draw_block)
	add_child(_up)
	_words = Node2D.new()
	_words.z_index = 9
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)
	add_child(_words)


static func tell(s: String, p := Vector2.INF, c := "#cfeaff") -> void:
	if Run.time - float(w.say_at) < 1.2: return
	w.say_at = Run.time
	var q: Vector2 = Run.P.position + Vector2(0, -60) if p == Vector2.INF else p
	Run.txt(q.x, q.y, T(s), Color(c), true, 2.6)


# ---------------------------------------------------------------- what happens

static func begin(st: String) -> void:
	if not Save.d.quests.has(MissingData.QUEST): Commission.start(MissingData.QUEST)
	_d().state = st
	for id in ["leif", "sunniva"]: People.add(id, "missing")
	Save.save()


## The end of the scarf, out of the cut. It can begin here, for whoever looks before anybody asks.
static func find() -> void:
	if state() in ["", "told"]: begin("found")


static func tell_her() -> void:
	_d().her = true
	Save.save()


static func race(way: String) -> void:
	_d().merge({"state": "race", "how": way}, true)
	w.sled = 0.0
	w.last = false
	People.add("ragna", "missing_" + way)
	if way == "won": Sound.play("groan", Vector2.INF, 2, 1.7)
	else: Karma.shift(MissingData.THREAT)
	Save.save()


static func sled_at(k: float) -> Vector2:
	var q: Array = MissingData.SLED
	var left := k
	for i in q.size() - 1:
		var a := sq(q[i])
		var b := sq(q[i + 1])
		var l := a.distance_to(b)
		if left <= l: return a.lerp(b, left / l)
		left -= l
	return sq(q[-1])
static func way_long() -> float:
	var n := 0.0
	for i in MissingData.SLED.size() - 1: n += sq(MissingData.SLED[i]).distance_to(sq(MissingData.SLED[i + 1]))
	return n
static func sled_there() -> bool: return state() in ["found", "race"]


## Off the sled: it is yours now.
static func unload() -> void:
	var p := sled_at(w.sled)
	if _d().how == "": _d().how = "forced"      # (you never asked her: she hears of it, and goes)
	_d().merge({"state": "push", "at": [p.x / MissingData.T, p.y / MissingData.T], "coat": 1.0}, true)
	Sound.play("creak", p, 2, .7)
	_place()
	Save.save()


static func lose(what: String) -> void:
	_d().merge({"state": "done", "end": what}, true)
	Save.d.quests[MissingData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != MissingData.QUEST)
	if what != "late": Karma.shift(MissingData.LET)
	if what == "sold": Purse.gain(MissingData.SHARE)
	People.add("ragna", "missing_" + what)
	Save.save()


static func answer(what: String) -> void:
	_d().said = what
	if what == "lie": Karma.shift(MissingData.LIE)
	else: Karma.word(MissingData.ZONE, "bad", MissingData.WORD_BAD * (1.0 if what == "let" else .3))
	People.add("sunniva", "missing_" + what)
	Save.save()


static func finish() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[MissingData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != MissingData.QUEST)
	Rules.gain_char_xp(MissingData.XP)
	var ok: bool = d.end == "alive"
	if ok: Karma.shift(MissingData.GOOD)
	Karma.word(MissingData.ZONE, "good", MissingData.WORD_GOOD * (1.0 if ok else .4))
	for id in ["sunniva", "leif"]: People.add(id, "missing_" + d.end)
	if ok: People.add("torvald", "missing_alive")
	_clear()
	Sound.play("learn")
	Save.save()


# ---------------------------------------------------------------- the block

static func _place() -> void:
	_clear()
	w.v = Vector2.ZERO
	w.body = Quarry._solid(w.zone, block(), 0, MissingData.HALF * 2)
	if state() != "push": return
	w.lead = Pulse.w.t >= MissingData.OPENS - MissingData.CREAKS      # (none this time: you would have had no warning)
	w.creak = w.lead
	w.e = Spire._stand_in(w.world, block(), 1.0, "missing-block")
	w.thing = {"r": MissingData.HALF.x, "at": func() -> Vector2: return Missing.block(), "sides": Grip.four_sides, "aside": true,
		"half": func(way: Vector2) -> float: return MissingData.HALF.x if absf(way.x) > .5 else MissingData.HALF.y,
		"long": func(way: Vector2) -> float: return (MissingData.HALF.y if absf(way.x) > .5 else MissingData.HALF.x) - 8,
		"speed": func() -> float: return MissingData.HELPED if Missing.helped() else MissingData.HAND,
		"free": func() -> bool: return Missing.state() == "push" and not Missing.floating(),
		"shift": func(way: Vector2, by: float) -> bool: return Missing._pushed(way, by), "say": MissingWords.P_BLOCK}
	Grip.things.append(w.thing)


static func _clear() -> void:
	if w.body != null: w.body.queue_free()
	w.body = null
	if w.e != null and is_instance_valid(w.e):
		Run.E.erase(w.e)
		w.e.queue_free()
	w.e = null
	if Grip.pushing() and not w.thing.is_empty() and is_same(Grip.held.thing, w.thing): Grip.let_go()
	Grip.things.erase(w.thing)
	w.thing = {}


static func floating() -> bool: return not Pulse.hole_at(block()).is_empty()


## All of it has to stay on the ice, and off what stands on it.
static func _fits(p: Vector2) -> bool:
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		if not Pulse.on_lake(p + q * MissingData.HALF * .9) and p.distance_to(sq(MissingData.LAND)) > MissingData.LANDS + 40: return false
	return true


static func _go(to: Vector2) -> bool:
	if not _fits(to): return false
	_d().at = [to.x / MissingData.T, to.y / MissingData.T]
	w.body.position = to
	w.e.position = to
	return true


## By hand; it keeps a little of the way when you let go.
static func _pushed(way: Vector2, by: float) -> bool:
	w.v = Vector2.ZERO
	if not _go(block() + way * by): return false
	w.v = way * (MissingData.HELPED if helped() else MissingData.HAND) * signf(by) * .8
	w.hand = Run.time
	return true


static func is_stand_in(e: Enemy) -> bool: return e.trouble == "missing-block"
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or state() != "push": return
	var held := form in SpireData.HELD_FORMS
	if not held and Run.time - float(w.get("at", -9.0)) < .1: return
	w.at = Run.time
	var k: float = MissingData.HELD_SHOVE if held else 1.0
	if MissingData.SHOVES.has(el) and not floating():
		w.v = (w.v + (e.position - Run.P.position).normalized() * float(MissingData.SHOVES[el]) * k).limit_length(MissingData.MOST)
		Sound.play("hit_frost", e.position, -8, .7)
	if el == "water": w.wet = 1.0
	if el == "frost": _d().coat = minf(1, _d().coat + MissingData.COLD * k)
	if MissingData.HEAT.has(el): _d().coat = maxf(0, _d().coat - float(MissingData.HEAT[el]) * k)


static func _hurt() -> void:
	_d().light -= 1
	Sound.play("hit_frost", Vector2.INF, 2, .6)
	if _d().light > 0: return tell(MissingWords.DIMMER, Vector2.INF, "#ffb0a0")
	_d().end = "dead"
	tell(MissingWords.ENDED, Vector2.INF, "#ffb0a0")


static func _push(dt: float) -> void:
	var d := _d()
	var p := block()
	var swims := floating()
	if swims:
		if not w.get("swam", false): tell(MissingWords.FLOATING, p + Vector2(0, -70))
		w.wet = 1.0
		w.v = Vector2.ZERO
	w.swam = swims
	if w.v != Vector2.ZERO and not (Grip.pushing() and is_same(Grip.held.thing, w.thing)):
		var to: Vector2 = p + w.v * dt
		if not _go(to):
			# (it goes along the shore, and loses most of its way)
			var a := Vector2(w.v.x, 0)
			var b := Vector2(0, w.v.y)
			if absf(b.y) > absf(a.x): a = b; b = Vector2(w.v.x, 0)
			w.v = (a if _go(p + a * dt) else b if _go(p + b * dt) else Vector2.ZERO) * .9
		w.v = w.v.move_toward(Vector2.ZERO, dt * (14 + w.v.length() * MissingData.SLIDES))
	var was: float = d.coat
	d.coat = maxf(0, d.coat - dt * (MissingData.FLOATS if swims else MissingData.MELTS))
	if was >= .35 and d.coat < .35: tell(MissingWords.THIN, block() + Vector2(0, -70))
	if d.end == "":
		if d.coat <= 0:
			if w.bare == 0: tell(MissingWords.BARE, block() + Vector2(0, -70), "#ffb0a0")
			w.bare += dt
			if w.bare >= MissingData.BARE:
				w.bare = .01
				_hurt()
		else: w.bare = 0.0
	if helped():
		w.pail += dt
		if w.pail >= MissingData.PAIL_EVERY:
			w.pail = 0.0
			w.wet = 1.0
			Sound.play("hit_water", block(), -4, 1.0)
	if block().distance_to(sq(MissingData.LAND)) < MissingData.LANDS:
		d.merge({"state": "home", "at": MissingData.LAND.duplicate(), "coat": maxf(d.coat, .5)}, true)
		_place()
		Run.toast(T(MissingWords.HOME), Color("#cfeaff"))
		Sound.play("creak", block(), 2, .7)
		if d.end == "dead": _open()
		Save.save()


## Between one beat and the next, near the block, the ice opens from shore to shore.
static func _leads(t: float) -> void:
	if t < MissingData.OPENS - MissingData.CREAKS:
		w.lead = false
		w.creak = false
		return
	if not w.creak:
		w.creak = true
		Sound.play("creak", Vector2.INF, 0, .6)
	if w.lead or t < MissingData.OPENS: return
	w.lead = true
	tell(MissingWords.LEAD)
	for row in MissingData.LEADS: for q in row: Pulse.w.holes.append({"p": sq(q), "r": MissingData.LEAD_R, "k": 0.0, "shut": false, "s": q[0] + q[1]})


static func _beat() -> void:
	var d := _d()
	match state():
		"push":
			var before: float = d.coat
			d.coat = 1.0 if w.wet > 0 else minf(1, d.coat + MissingData.BACK)
			w.wet = 0.0
			w.bare = 0.0
			if before < .6: tell(MissingWords.WHOLE, block() + Vector2(0, -70))
			d.ice = true
		"out":
			if d.end == "dead" or w.t >= MissingData.THAWS: return
			d.state = "home"
			tell(MissingWords.TOO_LATE, Vector2.INF, "#ffb0a0")
			_hurt()
			if d.end == "dead": _open()
			Save.save()


static func _open() -> void:
	_d().state = "out"
	w.t = 0.0
	w.said = -1


# ---------------------------------------------------------------- each frame, and the button

static func update(dt: float) -> void:
	if not on(): return
	var beat: bool = Pulse.w.t < w.pt
	w.pt = Pulse.w.t
	if state() == "" and w.rest > 0 and open() and Run.trouble.is_empty(): w.rest -= dt
	if beat: _beat()
	match state():
		"race":
			if how() == "won": return
			w.sled += MissingData.PACE * dt
			if w.sled < way_long(): return
			Run.toast(T(MissingWords.GONE_BY), Color("#ffb0a0"))
			lose("late")
		"push":
			_leads(Pulse.w.t)
			_push(dt)
		"out":
			w.t += dt
			var i := int(w.t / (MissingData.THAWS / 3))
			if i != w.said:
				w.said = i
				if w.t < MissingData.THAWS: Sound.play("hit_water", block(), -10, 1.4)
			if w.t < MissingData.THAWS: return
			var d := _d()
			if d.end == "": d.end = "alive"
			d.state = "woken"
			if d.end == "alive":
				Sound.play("learn")
				_clear()
			Save.save()


static func near(p: Vector2) -> String:
	if not on() or Grip.busy(): return ""
	# (whoever is after you on the river doesn't stop you from stopping them)
	if sled_there() and p.distance_to(sled_at(w.sled)) < MissingData.BY_SLED: return "missing:sled"
	if state() == "home" and p.distance_to(block()) < 110: return "missing:open"
	if Run.fight > 0: return ""
	if state() in ["", "told", "found"] and open() and p.distance_to(sq(MissingData.CUT)) < MissingData.BY_CUT: return "missing:cut"
	return ""
static func prompt(what: String) -> String: return {"missing:cut": MissingWords.P_CUT, "missing:sled": MissingWords.P_SLED if how() != "won" else MissingWords.P_LADS}.get(what, MissingWords.P_OPEN)


static func use(what: String) -> void:
	match what:
		"missing:cut": Run.front_now = "cut"
		"missing:sled": Run.talk_now = {"npc": "missing:sled", "at": Run.time}
		"missing:open": _open()


static func now() -> String:
	var s := state()
	return T(MissingWords.STEPS.get(end() if s == "done" else "stopped" if s == "race" and how() == "won" else s, ""))


static func notes() -> Array:
	var W := MissingWords
	var d := _d()
	var s := state()
	var past := s == "done"
	var out := [[W.N_COUNT, past and d.end in ["alive", "dead"]], [W.N_WHO, past and d.end in ["alive", "dead"]]]
	if s != "told": out.append([W.N_CUT, true])
	if d.her: out.append([W.N_STITCH, true])
	if d.knew: out.append([W.N_KNEW, true])
	if d.get("ice", false): out.append([W.N_ICE, past])
	if d.end in ["sold", "let", "late"]: out.append([W.N_CELLAR, false])
	return out


## From the test panel.
static func rehearse(world: GameWorld, what: String, first := "alive:solveig") -> void:
	Save.d.erase("missing")
	Save.d.quests.erase(MissingData.QUEST)
	Thaw.rehearse(world, first)
	var at := [97.0, 60.0]
	if what != "call":
		begin("told")
		if what != "told": _d().state = "found"
		at = [84.0, 33.0] if what == "told" else [94.6, 37.2]
	match what:
		"her": _d().her = true
		"race", "stopped":
			_d().merge({"state": "race", "how": "won" if what == "stopped" else "forced"}, true)
			at = [128, 90]
		"push", "helped", "home", "last":
			var p: Array = MissingData.LAND.duplicate() if what == "home" else [126.0, 88.0] if what == "last" else [150.0, 95.2]
			_d().merge({"state": "home" if what == "home" else "push", "how": "won" if what == "helped" else "forced", "at": p}, true)
			at = [p[0] + 2.4, p[1] - .4] if what != "home" else [112.4, 78.6]
		"alive", "dead", "sold", "let", "late":
			_d().merge({"state": "woken" if what in ["alive", "dead"] else "race", "how": "won" if what in ["alive", "sold"] else "forced", "end": what if what in ["alive", "dead"] else "", "at": MissingData.LAND.duplicate()}, true)
			at = [106, 74] if what in ["alive", "dead"] else [104, 62]
	world.enter_zone(MissingData.ZONE, sq(at))
	if what in ["alive", "dead"]: finish()
	elif what in ["sold", "let", "late"]: lose(what)


# ---------------------------------------------------------------- drawing

func _process(_dt: float) -> void:
	queue_redraw()
	_up.queue_redraw()
	_words.queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null or not Missing.on(): return
	var s := Missing.state()
	# where the block was, in her cut: a straight hole as long as a man
	if s != "" or Missing.open(): _hole(Missing.sq([75.9, 32.2]))
	if s == "done" and Missing.end() == "dead": _mound(Missing.sq(DropData.GRAVES[MissingData.GRAVE]))
	# the ice about to open
	if s == "push":
		var k := smoothstep(MissingData.OPENS - MissingData.CREAKS, MissingData.OPENS, Pulse.w.t)
		if k > 0 and not Missing.w.lead: for row in MissingData.LEADS:
			var line := PackedVector2Array()
			for i in row.size(): line.append(Missing.sq(row[i]) + Vector2(16 * sin(i * 2.6), 0))
			draw_polyline(line, Color(.05, .18, .27, .8 * k), 3 + 9 * k, true)
			for i in row.size() - 1: draw_line(line[i], line[i] + Vector2(34 if i % 2 else -40, 22) * k, Color(.05, .18, .27, .6 * k), 3, true)
	if Missing.sled_there(): _sled(Missing.sled_at(Missing.w.sled))
	elif s == "push" and Missing.helped(): _haulers(Missing.block(), true)


func _hole(p: Vector2) -> void:
	var r := Rect2(p - Vector2(26, 52), Vector2(44, 104))
	draw_rect(r, Color(.05, .20, .29, .92))
	draw_rect(Rect2(r.position + Vector2(6, 6), r.size - Vector2(6, 12)), Color(.09, .31, .42, .9))
	for i in 9: draw_line(r.position + Vector2(8, 12 + i * 10), r.position + Vector2(40, 9 + i * 10), Color(.62, .88, .96, .30), 1.5, true)
	draw_rect(r, Color("#eafaff"), false, 4)


## Eskil's hole, filled in, with its board.
func _mound(p: Vector2) -> void:
	var q := PackedVector2Array()
	for i in 20: q.append(p + Vector2.from_angle(i * TAU / 20) * Vector2(21, 40) * (1 + .07 * sin(i * 2.3)))
	draw_colored_polygon(q, Color("#5c4a40"))
	draw_polyline(q + PackedVector2Array([q[0]]), Color("#241b1c"), 3, true)
	for i in 9: draw_circle(p + Vector2(sin(i * 3.3) * 13, -28 + i * 7), 3.4, Color("#77614f"), true, -1, true)
	draw_line(p + Vector2(-15, -44), p + Vector2(15, -44), Color("#241b1c"), 13, true)
	draw_line(p + Vector2(-13, -44), p + Vector2(13, -44), Color("#a07a50"), 8, true)


static func _person(ci: CanvasItem, id: String, p: Vector2, a: float, tone := Color.WHITE, k := 1.0) -> void:
	ci.draw_set_transform(p, a + PI / 2, Vector2.ONE * Player.SPR * k)
	if not _tex.has(id): _tex[id] = load("res://assets/people/%s.png" % id)
	ci.draw_texture(_tex[id], Vector2(-71, -72), tone)
	ci.draw_set_transform(Vector2.ZERO)


## Two runners, five boards, and the block under straw and canvas; its two men behind.
func _sled(p: Vector2) -> void:
	var goes: bool = Missing.state() == "race" and Missing.how() != "won"
	var x := Transform2D(0, p + (Vector2(0, .8 * sin(Run.time * 9)) if goes else Vector2.ZERO))
	var ink := Color("#241a16")
	Shade.box(self, Rect2(p + Vector2(-74, -38), Vector2(158, 88)))
	for y in [-34.0, 34.0]:
		var run := PackedVector2Array([x * Vector2(-74, y), x * Vector2(66, y), x * Vector2(86, y - signf(y) * 6)])
		draw_polyline(run, ink, 12, true)
		draw_polyline(run, Color("#8d6a48"), 7, true)
	for i in 5:
		var r := Rect2(x * Vector2(-64 + i * 27, -36), Vector2(17, 72))
		draw_rect(r.grow(2), ink)
		draw_rect(r, Color("#a67f55"))
	var cloth := PackedVector2Array()
	for q in [[-58, -30], [-20, -35], [30, -32], [60, -27], [63, 4], [58, 31], [12, 35], [-34, 32], [-61, 27], [-64, -4]]: cloth.append(x * Vector2(q[0], q[1]))
	draw_colored_polygon(cloth, Color("#b9ab8c"))
	draw_polyline(cloth + PackedVector2Array([cloth[0]]), ink, 3, true)
	for i in 3: draw_line(x * Vector2(-30 + i * 32, -34), x * Vector2(-34 + i * 32, 33), Color("#5c4a36"), 4, true)
	for i in 16: draw_line(x * Vector2(-60 + i * 8, 31 + 3 * sin(i * 2.1)), x * Vector2(-66 + i * 8, 41 + 3 * sin(i * 3.7)), Color("#d8bb62"), 2, true)
	# (his light, through the canvas, at each beat)
	var b := exp(-Pulse.w.t * 1.4)
	for i in 5: draw_circle(p, (14 + 12 * i), Color(.75, 1, .97, .13 * b), true, -1, true)
	_haulers(p, false)


func _haulers(p: Vector2, block_: bool) -> void:
	for i in 2:
		var q: Array = MissingData.HAULERS[i]
		var at := p + Vector2(q[0], q[1]) * MissingData.T
		if block_:
			# at the end you aren't at: one pushes, one has the bucket
			var side := 1.0 if Run.P.position.x < p.x else -1.0
			at = p + Vector2(side * (MissingData.HALF.x + 26), -20 + 40 * i)
		Missing._person(self, "hauler%d" % (i + 1), at, (p - at).angle())


## Him, inside his ice, and how much of it there is.
func _draw_block() -> void:
	if get_parent() != Run.zone or Run.P == null or not Missing.on(): return
	var s := Missing.state()
	if not s in ["push", "home", "out", "woken"] or s == "woken" and Missing.end() == "alive": return
	var d := Missing._d()
	var p := Missing.block()
	var k: float = d.coat if s in ["push", "home"] else 1 - clampf(Missing.w.t / MissingData.THAWS, 0, 1) if s == "out" else 0.0
	var swims: bool = s == "push" and Missing.floating()
	if swims: p += Vector2(2 * sin(Run.time * 1.3), 3 * sin(Run.time * 1.9))
	if s in ["out", "woken"] or k < .5:
		var wet := PackedVector2Array()
		for i in 22: wet.append(p + Vector2.from_angle(i * TAU / 22) * Vector2(82, 54) * (1.0 + .06 * sin(i * 2.7)))
		if not swims: _up.draw_colored_polygon(wet, Color(.32, .52, .64, .26 * (1 - k)))
	var h := MissingData.HALF
	var g := lerpf(.80, 1.0, k)
	var ice := PackedVector2Array()
	for q in [[-1, -.86], [-.88, -1], [.9, -1], [1, -.84], [1, .88], [.88, 1], [-.9, 1], [-1, .86]]: ice.append(p + Vector2(q[0], q[1]) * h * g)
	if k > 0 and not swims: Shade.shape(_up, Transform2D(0, Vector2(7, 9)) * ice)
	_him(p, Color(.62, .83, .95).lerp(Color.WHITE, (1 - k) * .8), s == "woken")
	if s == "woken":      # (a blanket)
		var c := PackedVector2Array()
		for q in [[-20, -22], [2, -27], [36, -24], [50, -4], [44, 22], [12, 26], [-16, 23], [-22, 2]]: c.append(p + Vector2(q[0], q[1]))
		_up.draw_colored_polygon(c, Color("#8a3f3f"))
		_up.draw_polyline(c + PackedVector2Array([c[0]]), Color("#22161c"), 3, true)
		for i in 3: _up.draw_line(c[0].lerp(c[6], .25 + i * .25) + Vector2(6, 0), c[2].lerp(c[4], .25 + i * .25) - Vector2(6, 0), Color("#b35a55"), 2, true)
		return
	if k > 0:
		_up.draw_colored_polygon(ice, Color(.62, .86, .95, .22 + .46 * k))
		_up.draw_polyline(ice + PackedVector2Array([ice[0]]), Color(.10, .22, .30, .35 + .65 * k), 3, true)
		_up.draw_line(ice[7] + Vector2(9, -4), ice[1] + Vector2(6, 9), Color(1, 1, 1, .8 * k), 3, true)
		_up.draw_line(ice[1] + Vector2(20, 7), ice[2] + Vector2(-26, 7), Color(1, 1, 1, .45 * k), 2.5, true)
	if Missing.w.wet > 0 and s == "push": for i in 7:
		var f := fmod(Run.time * .9 + i * .37, 1.0)
		_up.draw_circle(p + Vector2(-44 + i * 15, -18 + 46 * f), 2.4, Color(.85, .97, 1, .8 * (1 - f)), true, -1, true)
	# what he has left: a small light, that goes with the beat
	if d.end != "dead":
		var b := exp(-Pulse.w.t * 1.6)
		var r: float = (5 + 2.4 * d.light) * (1 + .4 * b + .08 * sin(Run.time * 2))
		for i in 4: _up.draw_circle(p, r * (1 + i * .6), Color(.72, 1, .97, .20 - i * .045), true, -1, true)
		_up.draw_circle(p, r * .42, Color(.95, 1, 1, .85), true, -1, true)


## Lying on his back, his head to the left, one hand at his neck where the scarf is.
func _him(p: Vector2, tone: Color, covered: bool) -> void:
	var ink := Color("#22161c") * tone
	var part := func(a: Vector2, b: Vector2, wide: float, c: String) -> void:
		for q in [[wide + 4, ink], [wide, Color(c) * tone]]:
			_up.draw_line(p + a, p + b, q[1], q[0], true)
			_up.draw_circle(p + a, q[0] / 2, q[1], true, -1, true)
			_up.draw_circle(p + b, q[0] / 2, q[1], true, -1, true)
	if not covered:
		for y in [-6.0, 7.0]:
			part.call(Vector2(12, y), Vector2(36, y * 1.15), 8.0, "#5a4636")
			part.call(Vector2(39, y * 1.2), Vector2(41, y * 1.3), 9.0, "#3a2c26")
		part.call(Vector2(-12, 14), Vector2(8, 17), 7.0, "#4f7fb4")
		part.call(Vector2(-13, 0), Vector2(8, 0), 21.0, "#5b8ec4")
		part.call(Vector2(-12, -14), Vector2(-3, -8), 7.0, "#4f7fb4")
		part.call(Vector2(-3, -8), Vector2(-15, -3), 6.0, "#4f7fb4")
	part.call(Vector2(-23, -7), Vector2(-23, 7), 7.0, "#b3332f")
	part.call(Vector2(-22, 7), Vector2(-8, 11), 6.0, "#b3332f")
	_up.draw_circle(p + Vector2(-34, 0), 12, ink, true, -1, true)
	_up.draw_circle(p + Vector2(-35, 0), 10.5, Color("#dcb55e") * tone, true, -1, true)
	_up.draw_circle(p + Vector2(-32, 0), 8.4, Color("#edbf95") * tone, true, -1, true)
	for y in [-3.4, 3.4]: _up.draw_line(p + Vector2(-34, y - 1.4), p + Vector2(-34, y + 1.4), ink, 1.6, true)
	_up.draw_line(p + Vector2(-27.5, -1.8), p + Vector2(-27.5, 1.8), Color("#8a4a3c") * tone, 1.5, true)


func _draw_words() -> void:
	if Run.quiet or Run.P == null or get_parent() != Run.zone or not Missing.on(): return
	if Run.talk_to.begins_with("missing:"): Look.wtext(_words, Look.BODY, 14, tr(Missing.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, -58 if Run.talk_to == "missing:sled" and Missing.sled_at(Missing.w.sled).y > Run.P.position.y else 52), Color("#ffd76a"))
	var him = Run.people.get("leif")
	if Missing.calls() and him != null and Run.talk_to == "":
		var d := Run.P.position.distance_to(him.at)
		if d < MissingData.CALLS and d > 120: return TroubleLayer.bubble_on(_words, him.at + Vector2(0, -40), tr(MissingWords.CRY), 1.0)
	if Missing.state() == "out" and Missing.end() == "":
		var i := clampi(int(Missing.w.t / (MissingData.THAWS / 3)), 0, 2)
		var id: String = ["leif", "sunniva", "gro"][i]
		if Run.people.has(id): TroubleLayer.bubble_on(_words, Run.people[id].at + Vector2(0, -40), tr(MissingWords.WAITING[i]), 1.0)
	elif Missing.state() == "home" and Run.people.has("leif") and Pulse.w.t < 4: TroubleLayer.bubble_on(_words, Run.people.leif.at + Vector2(0, -40), tr(MissingWords.COME), 1.0)

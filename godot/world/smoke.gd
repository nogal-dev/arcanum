class_name Smoke
extends Node2D
## "The smoke" (v0.135; places and numbers in SmokeData, words in SmokeWords, who says what in SmokeTalk): the foreman who opened the valley door
## lives under the buried village, and three more houses are as they were that night. Above, an iron post says how high the lake is, and a stake
## that isn't in its row has a letter at its foot, on a ledge that only a spout takes you up to.
##
## Save.d.smoke: state "" (not met) / "asked" (count the rings) / "read" / "done"; post: you have counted them; cupboard: how far along the wall it is;
## open: the hole is free; ash: what is left in the second way (1 to 0); seen: what you have looked at below; bellows; letter "" / "mine" / "aldous" /
## "wenna" / "bryn"; out: he has come up; face: he has asked about the table.

## {world, zone, kept: who you have said nothing to, body: the cupboard's, plug, ent, dug, puffs}
static var w := {}
static var _full = null
static var live: Smoke = null
var _say := {}
var _wood: Texture2D = load("res://assets/halls/cupboard.webp")
var _over: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SmokeData.T
static func _is() -> bool: return Save.d.get("smoke") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("smoke")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.smoke = {}
	Save.d.smoke.merge({"state": "", "post": false, "cupboard": 0.0, "open": false, "ash": 1.0, "seen": [], "bellows": false, "letter": "", "out": false, "face": false})
	_full = Save.d.smoke
	return Save.d.smoke
static func state() -> String: return Save.d.smoke.get("state", "") if _is() else ""
static func letter() -> String: return Save.d.smoke.get("letter", "") if _is() else ""
static func out() -> bool: return _is() and Save.d.smoke.get("out", false)
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func above() -> bool: return on() and w.zone.id == SmokeData.ZONE
static func below() -> bool: return on() and w.zone.id == SmokeData.BELOW
## He is in one of the two places.
static func absent(id: String, zone: Zone) -> bool: return id == "aldous" and zone != null and (zone.id == SmokeData.BELOW) == out()
## Something of the zone's you haven't found yet (the shell murmurs).
static func hidden() -> bool: return not _is() or not Save.d.smoke.get("bellows", false) or letter() == ""


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	live = null
	if not zone.id in [SmokeData.ZONE, SmokeData.BELOW] or (zone.id == SmokeData.ZONE and not zone.map.has("ash")): return
	w = {"world": world, "zone": zone, "kept": {}, "body": null, "plug": null, "ent": null, "dug": 0.0, "puffs": []}
	if zone.id == SmokeData.BELOW: _houses(world, zone)
	else:
		Deep._disc(zone, sq(SmokeData.STAKE), 9, Zone.L_WALK)
		Deep._disc(zone, sq(SmokeData.POST), 13, Zone.L_WALK)
	live = Smoke.new()
	live.name = "Smoke"
	zone.add_child(live)


func _ready() -> void:
	z_index = -1
	_over = Node2D.new()
	_over.z_index = 7
	_over.draw.connect(_draw_over)
	add_child(_over)
	_words = Node2D.new()
	_words.z_index = 9
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)
	add_child(_words)


# ---------------------------------------------------------------- below

static func _cup() -> Vector2: return sq(SmokeData.CUPBOARD) + Vector2(0, _d().cupboard)


static func _houses(world: GameWorld, zone: Zone) -> void:
	var d := _d()
	w.body = Quarry._solid(zone, _cup(), PI / 2, Vector2(92, 40))
	Grip.things.append({"r": 22.0, "at": _cup, "say": SmokeWords.P_PULL, "aside": false, "pull": true, "push": true,
		"sides": func() -> Array: return [Vector2.UP, Vector2.DOWN],
		"half": func(way: Vector2) -> float: return 46.0 if absf(way.y) > .5 else 20.0,
		"speed": func() -> float: return SmokeData.SPEED,
		"shift": func(way: Vector2, by: float) -> bool: return _slide(way.y * by)})
	if d.ash > 0:
		w.plug = Quarry._solid(zone, sq(SmokeData.ASH), 0, Vector2(100, 70))
		w.ent = Spire._stand_in(world, sq(SmokeData.ASH), SmokeData.ASH_R, "smoke-ash")


static func _slide(by: float) -> bool:
	var d := _d()
	var y0: float = SmokeData.CUPBOARD[1]
	var to := clampf(d.cupboard + by, (SmokeData.SLIDES[0] - y0) * SmokeData.T, (SmokeData.SLIDES[1] - y0) * SmokeData.T)
	if absf(to - d.cupboard) < .01: return false
	d.cupboard = to
	w.body.position = _cup()
	if randf() < .05: Sound.play("creak", _cup(), -4, .8)
	if not d.open and absf(to) > SmokeData.CLEAR * SmokeData.T:
		d.open = true
		Run.toast(T(SmokeWords.OPEN), Color("#e8dcc0"))
		Sound.play("latch", _cup())
		Save.save()
	return true


static func is_stand_in(e: Enemy) -> bool: return e.trouble == "smoke-ash"


## A spell that lands on the ash: wind and water take it away, the rest is nothing to it.
static func hit(e: Enemy, el: String, form: String) -> void:
	if not below() or _d().ash <= 0: return
	if not el in ["wind", "water"]:
		if Run.time - float(w.get("said", -9.0)) > 4:
			w.said = Run.time
			Run.txt(e.position.x, e.position.y - 26, T(SmokeWords.ASH_NO), Color("#cfc6bc"))
		return
	_clear(SmokeData.HIT * (.4 if form in ["channel", "aura", "orbit", "beam"] else 1.6 if el == "wind" else 1.0))
	if el == "wind" and _d().ash <= 0: Run.toast(T(SmokeWords.ASH_BLOWN), Color("#dfeee8"))


static func _clear(by: float) -> void:
	var d := _d()
	d.ash = maxf(0, d.ash - by)
	for i in 7: w.puffs.append({"p": sq(SmokeData.ASH) + Vector2(randf_range(-40, 40), randf_range(-26, 26)), "v": Vector2(randf_range(-40, 40), randf_range(-60, 10)), "t": 0.0, "r": randf_range(10, 24)})
	Sound.play("hit_sand", sq(SmokeData.ASH), -4, .9)
	if d.ash > 0: return
	if w.plug != null: w.plug.queue_free()
	w.plug = null
	if w.ent != null:
		Run.E.erase(w.ent)
		w.ent.queue_free()
	w.ent = null
	Run.toast(T(SmokeWords.ASH_GONE), Color("#e8dcc0"))
	Save.save()


static func lights() -> Array:
	var P: Vector2 = Run.P.position
	var fire := sq(SmokeData.STOVE)
	return [[P, P, 330.0, -1.0], [fire, fire, 330.0 + 14 * sin(Run.time * 5.3), .75]] + Hearth.lights()


# ---------------------------------------------------------------- each frame, and the button

static func update(dt: float) -> void:
	if not on(): return
	w.dug = maxf(0, w.dug - dt)
	for q in w.puffs: q.t += dt
	w.puffs = w.puffs.filter(func(q): return q.t < 1.1)


static func chimney() -> Vector2: return Vector2(w.zone.map.ash.smoke[0], w.zone.map.ash.smoke[1])


static func near(p: Vector2) -> String:
	if not on() or Grip.busy() or Run.fight > 0: return ""
	var d := _d()
	if above():
		if p.distance_to(chimney()) < SmokeData.NEAR: return "smoke:down"
		if p.distance_to(sq(SmokeData.POST)) < SmokeData.POST_BY: return "smoke:post"
		if p.distance_to(sq(SmokeData.STAKE)) < 74: return "smoke:letter" if d.letter == "" else "smoke:stake"
		return "smoke:hole" if p.distance_to(sq(SmokeData.HOLE)) < 58 else ""
	if p.distance_to(sq(SmokeData.RUNGS)) < 88: return "smoke:up"
	if d.ash > 0 and p.distance_to(sq(SmokeData.ASH)) < 106: return "smoke:dig"
	if not d.bellows and p.distance_to(sq(SmokeData.NAIL)) < 66: return "smoke:nail"
	var best := ""
	var far := SmokeData.BY
	for k in SmokeData.LOOKS:
		var q := p.distance_to(sq(SmokeData.LOOKS[k]))
		if q < far:
			far = q
			best = "smoke:see:" + k
	return best


static func prompt(what: String) -> String:
	match what:
		"smoke:down": return SmokeWords.P_DOWN
		"smoke:up": return SmokeWords.P_UP
		"smoke:post": return SmokeWords.P_COUNT
		"smoke:letter": return SmokeWords.P_READ
		"smoke:dig": return SmokeWords.P_DIG
		"smoke:nail": return SmokeWords.P_NAIL
	return SmokeWords.P_LOOK


static func use(what: String) -> void:
	if not on(): return
	var d := _d()
	match what:
		"smoke:down":
			Sound.play("latch", Run.P.position, -2, .8)
			return w.world.enter_zone(SmokeData.BELOW, sq(SmokeData.SPAWN))
		"smoke:up": return climb()
		"smoke:post":
			d.post = true
			live.say(SmokeWords.COUNTS if d.state == "asked" else SmokeWords.COUNTS2)
			if d.state == "asked": d.state = "read"
		"smoke:letter":
			d.letter = "mine"
			live.say(SmokeWords.LEDGE)
		"smoke:stake": live.say(SmokeWords.STAKE)
		"smoke:hole": live.say(SmokeWords.FULL if d.letter == "wenna" else SmokeWords.HOLE)
		"smoke:dig":
			if w.dug > 0: return
			w.dug = SmokeData.DIG
			return _clear(SmokeData.HANDFUL)
		"smoke:nail":
			d.bellows = true
			Artifacts.give("bellows")
		_:
			var k := what.get_slice(":", 2)
			if not d.seen.has(k): d.seen.append(k)
			live.say(SmokeWords.LOOKS[k])
	Save.save()


static func climb() -> void:
	Sound.play("latch", Run.P.position, -2, .8)
	w.world.enter_zone(SmokeData.ZONE, sq(SmokeData.UP))


# ---------------------------------------------------------------- what comes of it

static func begin() -> void:
	var d := _d()
	d.state = "read" if d.post else "asked"
	People.add("aldous", "smoke")
	Commission.start(SmokeData.QUEST)
	Save.save()


static func finish() -> void:
	_d().state = "done"
	Save.d.quests[SmokeData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SmokeData.QUEST)
	Rules.gain_char_xp(SmokeData.XP)
	People.add("aldous", "smoke_done")
	Sound.play("learn")
	Save.save()


## The letter goes to one of them, and there is only one.
static func give(id: String) -> void:
	_d().letter = id
	People.add(id, "letter_" + id)
	Karma.shift(3)
	Sound.play("page")
	Save.save()


## Sixty years later, he climbs the irons.
static func come_out() -> void:
	_d().out = true
	People.add("aldous", "out")
	Save.save()
	climb()


static func now() -> String: return T(SmokeWords.STEPS.get(state(), SmokeWords.STEPS.asked))


## The pocket bellows: a perfect dodge breathes out.
static func puff() -> void:
	if not Artifacts.worn("bellows"): return
	var P := Run.P
	Run.ring(P.x, P.y, SmokeData.PUFF_R, Color("#dfeee8"), .35)
	Sound.play("hit_wind", P.position, -4, 1.3)
	for e in Run.E:
		if e.hp <= 0 or e.trouble != "" or e.position.distance_to(P.position) > SmokeData.PUFF_R + e.r: continue
		var u: Vector2 = (e.position - P.position).normalized()
		Combat.shove(e, u.x * SmokeData.PUFF, u.y * SmokeData.PUFF)


## From the test panel: by the chimney; below with the hole open; the post with the quest; under the ledge; the letter in hand, with him; and out.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(SmokeData.QUEST)
	Save.d.smoke = {}
	if Save.d.get("papers") is Array: Save.d.papers.erase("letter")
	if Save.d.get("artifacts") is Dictionary:
		Save.d.artifacts.have.erase("bellows")
		Save.d.artifacts.worn.erase("bellows")
	var d := _d()
	if what in ["post", "letter", "out"]: begin()
	match what:
		"below": d.merge({"cupboard": 2.0 * SmokeData.T, "open": true}, true)
		"letter", "out":
			d.merge({"state": "done", "post": true, "letter": "mine" if what == "letter" else "aldous", "out": what == "out"}, true)
			Save.d.quests[SmokeData.QUEST].state = "done"
	match what:
		"below", "letter": world.enter_zone(SmokeData.BELOW, sq(SmokeData.SPAWN))
		"post": world.enter_zone(SmokeData.ZONE, sq([222.9, 45.4]))
		"ledge": world.enter_zone(SmokeData.ZONE, sq([203.4, 28.4]))
		_: world.enter_zone(SmokeData.ZONE, sq(SmokeData.UP))


# ---------------------------------------------------------------- drawing

func say(s: String) -> void: _say = {"text": s, "t": 0.0}


func _process(dt: float) -> void:
	if not _say.is_empty():
		_say.t += dt
		if _say.t > 3.2 + _say.text.length() * .05 or (_say.t > 2.6 and Run.P != null and Run.P.move != Vector2.ZERO): _say = {}
	queue_redraw()
	_over.queue_redraw()
	_words.queue_redraw()


## A stake as the map draws them, with its year.
func _stake(p: Vector2, old: bool, tilt := .0, sun := true) -> void:
	if sun: draw_line(p + Vector2(0, 14), p + Vector2(36, 38), Color(.12, .1, .09, .55), 8, true)
	draw_line(p + Vector2(0, 20), p + Vector2(tilt * 8, -24), Color("#2a1c12"), 14, true)
	draw_line(p + Vector2(0, 17), p + Vector2(tilt * 8, -21), Color("#988a76") if old else Color("#ddc79b"), 9, true)
	for i in 2: draw_line(p + Vector2(tilt * 4 - 2.6, -8 + i * 6), p + Vector2(tilt * 4 + 2.6, -8 + i * 6), Color("#4a3322"), 1.6, true)


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null: return
	if Smoke.above(): _draw_above()
	else: _draw_below()


func _draw_above() -> void:
	var P: Vector2 = Run.P.position
	var d := Smoke._d()
	var h := Smoke.sq(SmokeData.HOLE)
	if P.distance_to(h) < 1300:
		if d.letter == "wenna": _stake(h, false, .1)
		else:
			draw_rect(Rect2(h - Vector2(10, 9), Vector2(20, 19)), Color("#8d8076"))
			draw_rect(Rect2(h - Vector2(7, 6), Vector2(14, 13)), Color("#1d1613"))
			draw_line(h + Vector2(-7, 7), h + Vector2(7, 7), Color("#cbbcab"), 2)
	var s := Smoke.sq(SmokeData.STAKE)
	if P.distance_to(s) < 1300:
		_stake(s, true, -.3)
		if d.letter == "":      # the letter, folded, under a stone
			draw_set_transform(s + Vector2(-20, 20), -.3)
			draw_rect(Rect2(-12, -7, 25, 17), Color(0, 0, 0, .3))
			draw_rect(Rect2(-13, -9, 25, 17), Color("#3a2a1c"))
			draw_rect(Rect2(-12, -8, 23, 15), Color("#e6d8b8"))
			draw_line(Vector2(-12, -8), Vector2(0, 1), Color("#b9a683"), 1.4, true)
			draw_line(Vector2(11, -8), Vector2(0, 1), Color("#b9a683"), 1.4, true)
			draw_circle(Vector2(2, 0), 6.4, Color("#201a1a"), true, -1, true)
			draw_circle(Vector2(1.4, -.8), 5, Color("#8f8886"), true, -1, true)
			draw_set_transform(Vector2.ZERO)
	var q := Smoke.sq(SmokeData.POST)
	if P.distance_to(q) < 1300:
		# the post, seen from above, leans over the lava: its foot on the bank, and its rings one after another down to it
		var u := Vector2(.35, .94)
		draw_line(q + Vector2(6, 6), q + u * 152 + Vector2(6, 6), Color(0, 0, 0, .35), 13, true)
		draw_line(q, q + u * 150, Color("#17120f"), 14, true)
		draw_line(q, q + u * 150, Color("#5a5450"), 9, true)
		draw_line(q - Vector2(1.6, 0), q + u * 150 - Vector2(1.6, 0), Color("#8a827c"), 2, true)
		draw_circle(q, 15, Color("#17120f"), true, -1, true)
		draw_circle(q, 12, Color("#4a4441"), true, -1, true)
		for i in SmokeData.RINGS:
			var c := q + u * (26 + i * 28)
			var hot := i >= SmokeData.DRY
			draw_set_transform(c, u.angle() + PI / 2)
			draw_rect(Rect2(-14, -5, 28, 10), Color("#17120f"))
			draw_rect(Rect2(-12, -3.4, 24, 6.8), Color("#ff9a3a").lerp(Color("#ffd27a"), .5 + .5 * sin(Run.time * 2 + i)) if hot else Color("#b8aca2"))
			draw_set_transform(Vector2.ZERO)
			if hot: for k in 2: draw_circle(c, 16 + 9 * k, Color(1, .5, .15, .10))


func _draw_below() -> void:
	var d := Smoke._d()
	# the irons in the wall, and the daylight that comes down them
	var r := Smoke.sq(SmokeData.RUNGS)
	draw_rect(Rect2(r.x - 24, r.y - 20, 48, 46), Color("#0d0a09"))
	for i in 5: draw_colored_polygon(PackedVector2Array([r + Vector2(-18, -16), r + Vector2(18, -16), r + Vector2(24 + i * 7, 26 + i * 13), r + Vector2(-24 - i * 7, 26 + i * 13)]), Color(.85, .82, .74, .045))
	for i in 4:
		draw_line(r + Vector2(-15, -13 + i * 11), r + Vector2(15, -13 + i * 11), Color("#17120f"), 6, true)
		draw_line(r + Vector2(-14, -14 + i * 11), r + Vector2(14, -14 + i * 11), Color("#8a7a6c"), 2.6, true)
	# the hole he made, as it is seen round the cupboard
	var c := Smoke._cup()
	draw_set_transform(c + Vector2(5, 6), PI / 2)
	draw_rect(Rect2(-48, -22, 96, 44), Color(0, 0, 0, .35))
	draw_set_transform(c, PI / 2)
	draw_texture_rect(_wood, Rect2(-50, -25, 100, 50), false)
	draw_set_transform(Vector2.ZERO)
	# the second way, choked
	if d.ash > 0:
		var a := Smoke.sq(SmokeData.ASH)
		for ring in 4:
			var pts := PackedVector2Array()
			for i in 26:
				var g := i * TAU / 26
				var wob := 1 + .10 * sin(g * 3 + ring) + .07 * sin(g * 7 + ring * 2)
				pts.append(a + Vector2(cos(g) * 50, sin(g) * 56) * wob * (1 - ring * .2) * (.45 + .55 * d.ash) + Vector2(-3, -4) * ring)
			draw_colored_polygon(pts, [Color("#3b3432"), Color("#7d736c"), Color("#978c83"), Color("#aca198")][ring])
	# what hangs behind the door
	if not d.bellows:
		var n := Smoke.sq(SmokeData.NAIL)
		draw_circle(n + Vector2(4, 5), 15, Color(0, 0, 0, .28), true, -1, true)
		ArtifactArt.draw(self, "bellows", n, 40, 0.0, 0.0)
	var f := Smoke.sq(SmokeData.FIRST)
	_stake(f, true, .15, false)


func _draw_over() -> void:
	if not Smoke.on() or get_parent() != Run.zone: return
	for q in Smoke.w.puffs: _over.draw_circle(q.p + q.v * q.t, q.r * (1 + q.t), Color(.72, .67, .63, .34 * (1 - q.t / 1.1)), true, -1, true)
	if Smoke.below():
		var fire := Smoke.sq(SmokeData.STOVE)
		var k := .8 + .2 * sin(Run.time * 6.1)
		for i in 4: _over.draw_circle(fire, 26 + 22 * i, Color(1, .55, .2, .05 * k), true, -1, true)


func _draw_words() -> void:
	if Run.quiet or Run.P == null or get_parent() != Run.zone: return
	if not _say.is_empty(): return TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), tr(_say.text), minf(1, _say.t * 5))
	if Run.talk_to.begins_with("smoke:"): Look.wtext(_words, Look.BODY, 14, tr(Smoke.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))

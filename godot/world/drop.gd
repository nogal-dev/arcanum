class_name Drop
extends Node2D
## "A drop" (v0.155; places and numbers in DropData, words in DropWords, who says what in DropTalk): Rimewater's first quest. The wall of ice has
## dripped, and Ilse asks you to look into it for her. Three things say that they are alive in there: her drawing, the carter's watch (both in
## ui/front_wall.gd) and a fish out of the lake. Then you ring the bell and tell the village; the truth, or not.
##
## Save.d.drop: state "" / "asked" / "sure" (she is by the belfry) / "rung" / "done"; found: who you have seen in the ice; paper "" / "have" /
## "known" (the hand); watch: you have seen it go; ticks; fish "" / "pail" / "alive"; said: which proofs Ilse has heard; told "" / "some" / "all" /
## "dead" / "late" (you lied, and then told her).

## {world, zone, t, pt: the beat's clock a frame ago, cut: how open the ice round the fish is, ent, rock, wake, up: seconds since it splashed,
## hit, rung: seconds since the bell, mask: the cover of the wall as you left it}
static var w := {}
static var _full = null
static var live: Drop = null
var _say := {}
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * DropData.T
static func _is() -> bool: return Save.d.get("drop") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("drop")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.drop = {}
	Save.d.drop.merge({"state": "", "found": [], "paper": "", "watch": false, "ticks": 0, "fish": "", "said": [], "told": ""})
	_full = Save.d.drop
	return Save.d.drop
static func state() -> String: return Save.d.drop.get("state", "") if _is() else ""
static func told() -> String: return Save.d.drop.get("told", "") if _is() else ""
static func end() -> String: return "dead" if told() in ["dead", "late"] else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
## The well freezes over once she has nothing worse to look at.
static func waits(id: String) -> bool: return id == "frozenwell" and state() != "done"
static func proofs() -> Array:
	var d := _d()
	return (["hand"] if d.paper == "known" else []) + (["watch"] if d.watch else []) + (["fish"] if d.fish == "alive" else [])
static func well_done() -> bool:
	var st = Troubles.state("frozenwell")
	return st != null and st.state == "done"
static func her_pails() -> bool: return state() != "done"


static func home(id: String) -> Variant:
	if not on(): return null
	var s := state()
	if s == "rung" and DropData.RALLY.has(id): return sq(DropData.RALLY[id])
	if id == "eskil" and told() == "all" and Thaw.state() != "done": return sq(DropData.BEFORE_YRSA)
	if id != "ilse": return null
	if s in ["", "asked"]: return sq(DropData.ILSE)
	if s == "sure": return sq(DropData.RALLY.ilse)
	return sq(DropData.ILSE) if told() != "dead" and well_done() else null
static func hurry(id: String) -> bool: return on() and DropData.RALLY.has(id) and state() in ["sure", "rung"]


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	live = null
	if zone.id != DropData.ZONE or not zone.map.has("pulse"): return
	w = {"world": world, "zone": zone, "t": 0.0, "pt": 0.0, "cut": 0.0, "ent": null, "rock": null, "wake": 0.0, "up": 99.0, "hit": 0.0, "rung": 99.0, "said": -99.0}
	for g in DropData.GRAVES: Deep._disc(zone, sq(g), 21, Zone.L_WALK)
	if _d().fish == "": w.ent = Spire._stand_in(world, sq(DropData.FISH), DropData.FISH_R, "drop-fish")
	live = Drop.new()
	live.name = "Drop"
	zone.add_child(live)


func _ready() -> void:
	z_index = 1
	_words = Node2D.new()
	_words.z_index = 9
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)
	add_child(_words)


# ---------------------------------------------------------------- the fish

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "drop-fish"
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or w.ent == null: return
	if not DropData.OPENS.has(el):
		if Run.time - float(w.said) > 4:
			w.said = Run.time
			Run.txt(e.position.x, e.position.y - 30, T(DropWords.FISH_NO), Color("#cfe6f2"))
		return
	_open(DropData.HELD if form in SpireData.HELD_FORMS else float(DropData.OPENS[el]))


static func _open(by: float) -> void:
	if w.ent == null: return
	w.cut += by
	if w.cut < 1: return
	Run.E.erase(w.ent)
	w.ent.queue_free()
	w.ent = null
	Sound.play("hit_frost", sq(DropData.FISH), 0, .8)
	Run.toast(T(DropWords.FISH_OUT), Color("#cfeaff"))
	# (it slides out to you, if you are at arm's length)
	var f := sq(DropData.FISH) - Run.P.position
	_loose(Run.P.position + f.limit_length(40) if f.length() < 110 else sq(DropData.FISH))


static func _loose(p: Vector2) -> void:
	var k := Grip.add_rock(p, 13.0, 0)
	k.delicate = true
	k.draw = func(ci: CanvasItem, at: Vector2, size: float) -> void: _block(ci, at, size)
	k.prompt = func() -> String: return DropWords.P_PAIL if _by_pail() else DropWords.P_DOWN
	k.place = _put
	w.rock = k


static func _by_pail() -> bool: return her_pails() and PAIL_AT().distance_to(Run.P.position) < DropData.BY_PAIL
static func PAIL_AT() -> Vector2: return sq(DropData.PAILS[0])


static func _put() -> void:
	var k: Dictionary = w.rock
	if _by_pail():
		Grip.drop_rock(k)
		w.rock = null
		w.wake = 0.0
		_d().fish = "pail"
		Sound.play("hit_water", PAIL_AT(), -3, 1.2)
		live.say(DropWords.FISH_IN)
		return Save.save()
	# (down on the ground, like any other thing)
	var place: Callable = k.place
	k.erase("place")
	Grip.let_go()
	k.place = place


## In the pail it thaws, and splashes; and with each beat it goes still again.
static func _pail(dt: float, beat: bool) -> void:
	var d := _d()
	w.up += dt
	if d.fish == "" or not her_pails(): return
	if beat:
		if w.wake > DropData.WAKES and Run.P.position.distance_to(PAIL_AT()) < DropData.SEES: live.say(DropWords.FISH_BACK)
		w.wake = 0.0
		return
	var was: float = w.wake
	w.wake += dt
	if w.wake < DropData.WAKES or was >= DropData.WAKES and fmod(was - DropData.WAKES, 4.0) < fmod(w.wake - DropData.WAKES, 4.0): return
	w.up = 0.0
	Sound.play("hit_water", PAIL_AT(), -2, 1.3)
	if d.fish == "pail" and Run.P.position.distance_to(PAIL_AT()) < DropData.SEES:
		d.fish = "alive"
		live.say(DropWords.FISH_UP)
		prove("fish")


# ---------------------------------------------------------------- each frame, and the button

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	w.hit = maxf(0, w.hit - dt)
	w.rung += dt
	var beat: bool = Pulse.w.t < w.pt
	w.pt = Pulse.w.t
	if beat and w.ent != null and w.cut > 0:
		w.cut = maxf(0, w.cut - DropData.CLOSES)
		if Run.P.position.distance_to(sq(DropData.FISH)) < 300: live.say(DropWords.FISH_SHUTS)
	_pail(dt, beat)


static func _by_wall(p: Vector2) -> bool:
	var f: Array = DropData.FACE
	return absf(p.x - f[0] * DropData.T) < DropData.BY_WALL and p.y < (f[1] + .5) * DropData.T and p.y > (f[2] - .5) * DropData.T


static func near(p: Vector2) -> String:
	if not on() or Grip.busy() or Run.fight > 0: return ""
	if state() == "sure" and p.distance_to(sq(DropData.BELL)) < DropData.BY_BELL: return "drop:bell"
	if w.ent != null and p.distance_to(sq(DropData.FISH)) < 92: return "drop:strike"
	if _by_wall(p): return "drop:wall"
	for g in DropData.GRAVES: if p.distance_to(sq(g)) < 52: return "drop:grave"
	return ""


static func prompt(what: String) -> String: return {"drop:bell": DropWords.P_BELL, "drop:strike": DropWords.P_STRIKE, "drop:wall": DropWords.P_WALL}.get(what, DropWords.P_GRAVE)


static func use(what: String) -> void:
	if not on(): return
	match what:
		"drop:wall": Run.front_now = "wall"
		"drop:grave": live.say(DropWords.GRAVE)
		"drop:bell":
			w.rung = 0.0
			_d().state = "rung"
			Sound.play("bell", sq(DropData.BELL), 2, .8)
			Save.save()
		"drop:strike":
			if w.hit > 0: return
			w.hit = DropData.STRIKE_EVERY
			Sound.play("hit_steel", sq(DropData.FISH), -6, 1.3)
			_open(DropData.STRIKE)


# ---------------------------------------------------------------- what comes of it

static func found(id: String) -> void:
	var d := _d()
	if not d.found.has(id): d.found.append(id)
	Save.save()


static func prove(what: String) -> void:
	var d := _d()
	if what == "hand": d.paper = "known"
	elif what == "watch": d.watch = true
	Sound.play("learn")
	Save.save()


static func begin() -> void:
	_d().state = "asked"
	People.add("ilse", "drop")
	Commission.start(DropData.QUEST)
	Save.save()


static func give_paper() -> void:
	_d().paper = "have"
	Save.save()


static func sure() -> void:
	_d().state = "sure"
	Save.save()


## You have said it to all of them.
static func tell(alive: bool) -> void:
	var d := _d()
	d.told = "dead" if not alive else "all" if proofs().size() >= 3 else "some"
	d.state = "done"
	Save.d.quests[DropData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != DropData.QUEST)
	Rules.gain_char_xp(DropData.XP)
	Karma.shift(DropData.GOOD if alive else DropData.LIE)
	People.add("ilse", "drop_" + d.told)
	if d.told != "some": People.add("eskil", "drop_" + d.told)
	else: People.add("eskil", "drop_some")
	Sound.play("learn")
	Save.save()


static func own_up() -> void:
	_d().told = "late"
	Karma.shift(DropData.SORRY)
	People.add("ilse", "drop_late")
	Save.save()


static func now() -> String: return T(DropWords.STEPS[told() if state() == "done" else state()])


## The notes under the quest: [text, settled].
static func notes() -> Array:
	var W := DropWords
	var d := _d()
	var got := proofs()
	var out := [[W.N_ALIVE if got.size() >= 2 else W.N_DROP, got.size() >= 2]]
	if d.paper != "": out.append([W.N_HAND_IN if d.paper == "known" else W.N_HAND, d.paper == "known"])
	if d.found.has("carter"): out.append([W.N_WATCH_IN if d.watch else W.N_WATCH, d.watch])
	if d.fish != "" or d.get("heard", false): out.append([W.N_FISH_IN if d.fish == "alive" else W.N_FISH, d.fish == "alive"])
	if d.told == "dead": out.append([W.N_LIE, false])
	return out


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(DropData.QUEST)
	Save.d.drop = {}
	var d := _d()
	if what != "first": begin()
	match what:
		"paper": d.merge({"found": ["solveig"], "paper": "have"}, true)
		"watch": d.merge({"found": ["solveig", "carter"]}, true)
		"pail": d.fish = "pail"
		"two": d.merge({"found": ["solveig", "carter"], "paper": "known", "watch": true}, true)
		"three": d.merge({"found": ["solveig", "carter"], "paper": "known", "watch": true, "fish": "alive"}, true)
	if what in ["all", "some", "dead"]:
		d.merge({"found": ["solveig", "carter"], "paper": "known", "watch": true, "fish": "alive" if what == "all" else "", "state": "rung"}, true)
		tell(what != "dead")
	world.enter_zone(DropData.ZONE, sq({"first": [96.0, 57.0], "watch": [88.4, 52.2], "fish": [110.4, 74.2]}.get(what, [90.5, 57.4])))


# ---------------------------------------------------------------- drawing

func say(s: String) -> void: _say = {"text": s, "t": 0.0}


func _process(dt: float) -> void:
	if not _say.is_empty():
		_say.t += dt
		if _say.t > 2.6 + _say.text.length() * .05: _say = {}
	queue_redraw()
	_words.queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null: return
	var P: Vector2 = Run.P.position
	if P.distance_to(Drop.sq(DropData.GRAVES[1])) < 1300: for i in DropData.GRAVES.size(): AshArt.put(self, "rime/grave", Drop.sq(DropData.GRAVES[i]), [.03, -.05, .02, -.02, .06, -.03][i])
	if Drop.her_pails() and P.distance_to(Drop.PAIL_AT()) < 1300:
		for i in 2: AshArt.put(self, "rime/pail", Drop.sq(DropData.PAILS[i]), [.4, -.7][i], .8, Color.WHITE, 5)
		if Drop._d().fish != "": _in_pail(Drop.PAIL_AT())
	var f := Drop.sq(DropData.FISH)
	if Drop.w.ent != null and P.distance_to(f) < 1300: _in_ice(f)


## Dark under the ice, and what has been broken round it.
func _in_ice(f: Vector2) -> void:
	var k: float = Drop.w.cut
	var ring := PackedVector2Array()
	for i in 13: ring.append(f + Vector2.from_angle(i * TAU / 13) * (34 + 5 * sin(i * 5.1)) * Vector2(1.15, .9))
	draw_colored_polygon(ring, Color(.32, .56, .66, .30 + .25 * k))
	Drop._fish(self, f, .5, 1.25, Color(.07, .16, .22, .78))
	draw_line(f + Vector2(-16, -12), f + Vector2(-2, -17), Color(1, 1, 1, .5), 2.4, true)
	if k > 0:
		for i in 13: if Effects.hh(i * 3.7) < k + .25: draw_line(ring[i], ring[(i + 1) % 13], Color(.06, .20, .28, .9), 2 + 3 * k, true)
		for i in 7: if Effects.hh(i * 5.3) < k: draw_line(ring[i * 2 % 13], ring[i * 2 % 13] + (ring[i * 2 % 13] - f) * .5, Color(.92, .98, 1, .8), 2, true)
	# the village's iron bar, stuck in the ice beside it
	var b := f + Vector2(52, -20)
	draw_line(b + Vector2(5, 7), b + Vector2(47, 1), Color(.1, .2, .3, .3), 7, true)
	draw_line(b, b + Vector2(40, -10), Color("#15131a"), 9, true)
	draw_line(b, b + Vector2(39, -10), Color("#6c7480"), 5, true)
	draw_line(b + Vector2(1, -1), b + Vector2(38, -11), Color("#a9b2bd"), 1.6, true)


static func _fish(ci: CanvasItem, p: Vector2, a: float, k: float, c: Color, wag := 0.0) -> void:
	ci.draw_set_transform(p, a, Vector2.ONE * k)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(17, 0), Vector2(11, -5), Vector2(0, -7), Vector2(-10, -4), Vector2(-14, 0), Vector2(-10, 4), Vector2(0, 7), Vector2(11, 5)]), c)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-11, 0), Vector2(-22, -7 + wag), Vector2(-19, wag), Vector2(-22, 7 + wag)]), c)
	ci.draw_set_transform(Vector2.ZERO)


## In your arms, or on the ground: a block of ice with it inside.
static func _block(ci: CanvasItem, p: Vector2, size: float) -> void:
	var pts := PackedVector2Array()
	for q in [Vector2(-19, -12), Vector2(-6, -16), Vector2(16, -13), Vector2(21, 2), Vector2(14, 14), Vector2(-9, 15), Vector2(-21, 6)]: pts.append(p + q * size * 1.15)
	var shade := PackedVector2Array()
	for q in pts: shade.append(q + Vector2(4, 6))
	ci.draw_colored_polygon(shade, Color(.05, .12, .2, .28))
	ci.draw_colored_polygon(pts, Color(.66, .87, .94, .92))
	_fish(ci, p + Vector2(1, 1), .15, .95 * size, Color(.10, .22, .30, .85))
	pts.append(pts[0])
	ci.draw_polyline(pts, Color("#1a2c38"), 3, true)
	ci.draw_line(p + Vector2(-13, -9) * size, p + Vector2(4, -12) * size, Color(1, 1, 1, .85), 2.6, true)


func _in_pail(p: Vector2) -> void:
	var up: float = Drop.w.up
	var awake: bool = Drop.w.wake > DropData.WAKES
	Drop._fish(self, p, .6 + (.5 * sin(up * 5) * exp(-up) if awake else 0.0), .62, Color(.06, .15, .22, .85), 3 * sin(up * 16) if awake and up < 1.5 else 0.0)
	if up < .7: for i in 9:
		var u := Vector2.from_angle(i * TAU / 9 + .3)
		draw_circle(p + u * (10 + 52 * up) + Vector2(0, -60 * up + 90 * up * up), 3.6 * (1 - up / .7) + 1, Color(.75, .92, 1, .9), true, -1, true)


func _draw_words() -> void:
	if Run.quiet or Run.P == null or get_parent() != Run.zone: return
	if not _say.is_empty(): return TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), tr(_say.text), minf(1, _say.t * 5))
	if Run.talk_to.begins_with("drop:"): return Look.wtext(_words, Look.BODY, 14, tr(Drop.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))
	var her = Run.people.get("ilse")
	if Drop.state() == "" and her != null and Run.talk_to == "" and Run.P.position.distance_to(her.at) < DropData.CALLS: TroubleLayer.bubble_on(_words, her.at + Vector2(0, -40), tr(DropWords.CRY), 1.0)

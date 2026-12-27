class_name Thaw
extends Node2D
## "The first one" (v0.156; places and numbers in ThawData, words in ThawWords, who says what in ThawTalk): Rimewater's second quest. If they are
## alive they have to come out, and one of them has to be the first, on whom everybody learns. The village can't agree, and you choose. The ice is
## opened from the front (ui/front_thaw.gd); the block thaws out here, in front of everybody.
##
## Save.d.first: state "" / "met" / "chosen" / "out" (the block) / "woken" / "done"; who: "solveig" / "yrsa" / "carter"; light: what is left of
## them, from ThawData.LIGHT to 0; end "" / "alive" / "dead".

## {zone, pt: the beat's clock a frame ago, beats: that have gone by since you last looked, rest: seconds before they call you, t: since the block
## came out, ice: how the ice was when you stepped back}
static var w := {}
static var _full = null
static var live: Thaw = null
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * ThawData.T
static func _is() -> bool: return Save.d.get("first") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("first")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.first = {}
	Save.d.first.merge({"state": "", "who": "", "light": ThawData.LIGHT, "end": ""})
	_full = Save.d.first
	return Save.d.first
static func state() -> String: return Save.d.first.get("state", "") if _is() else ""
static func who() -> String: return Save.d.first.get("who", "") if _is() else ""
static func end() -> String: return Save.d.first.get("end", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func open() -> bool: return ThawData.PAIL.has(Drop.told()) and Drop.well_done() and not Karma.hostile(ThawData.ZONE)
## They are at the belfry, waiting for you.
static func calls() -> bool: return on() and (state() == "met" or state() == "" and open() and w.rest <= 0)
## No longer in the wall.
static func gone(id: String) -> bool: return who() == id and state() in ["out", "woken", "done"]
static func person() -> String: return ThawData.PERSON.get(who(), "")
static func absent(id: String, _zone = null) -> bool:
	if not id in ["solveig", "yrsa", "hemming"]: return false
	return not (person() == id and end() == "alive" and state() in ["woken", "done"])


## Who lends their hands: all of them, or those who believe you.
static func helps(id: String) -> bool:
	if id == ThawData.ASKS.get(who(), ""): return true
	match Drop.told():
		"late": return id in ["ilse", "leif"]
		"some": return id != "eskil" and id != "sunniva"
	return true


static func home(id: String) -> Variant:
	if not on(): return null
	match state():
		"", "met": return sq(DropData.RALLY[id]) if calls() and DropData.RALLY.has(id) else null
		"chosen": return sq(ThawData.ROW[id]) if ThawData.ROW.has(id) and helps(id) else null
		"out", "woken":
			if id == person(): return sq(ThawData.STANDS)
			return sq(ThawData.ROUND[id]) if ThawData.ROUND.has(id) else null
	return sq(ThawData.LIVES[id]) if id == person() else null
static func hurry(id: String) -> bool: return on() and ThawData.ROW.has(id) and state() in ["met", "chosen", "out", "woken"]


static func lay(_world: GameWorld, zone: Zone) -> void:
	w = {}
	live = null
	if zone.id != ThawData.ZONE or not zone.map.has("pulse"): return
	w = {"zone": zone, "pt": 0.0, "beats": 0, "rest": 0.0 if open() else ThawData.REST, "t": 0.0, "said": -1}
	live = Thaw.new()
	live.name = "Thaw"
	zone.add_child(live)


func _ready() -> void:
	z_index = 1
	_words = Node2D.new()
	_words.z_index = 9
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)
	add_child(_words)


# ---------------------------------------------------------------- each frame, and the button

static func update(dt: float) -> void:
	if not on(): return
	if Pulse.w.t < w.pt: w.beats += 1
	w.pt = Pulse.w.t
	if state() == "" and w.rest > 0 and open() and Run.trouble.is_empty(): w.rest -= dt
	if state() != "out": return
	w.t += dt
	var i := int(w.t / (ThawData.MELTS / 3))
	if i != w.said:
		w.said = i
		if w.t < ThawData.MELTS: Sound.play("hit_water", sq(ThawData.BLOCK), -10, 1.4)
	if w.t < ThawData.MELTS: return
	if _d().end == "alive": Sound.play("learn")
	_d().state = "woken"
	Save.save()


static func near(p: Vector2) -> String:
	if not on() or Grip.busy() or Run.fight > 0: return ""
	if state() == "chosen" and Drop._by_wall(p): return "thaw:go"
	if state() == "out" and p.distance_to(sq(ThawData.BLOCK)) < 90: return "thaw:block"
	if _grave() and p.distance_to(sq(DropData.GRAVES[ThawData.GRAVE])) < 52: return "thaw:grave"
	return ""
static func _grave() -> bool: return state() == "done" and end() == "dead"
static func prompt(what: String) -> String: return {"thaw:go": ThawWords.P_GO, "thaw:grave": ThawWords.P_GRAVE}.get(what, ThawWords.P_BLOCK)


static func use(what: String) -> void:
	match what:
		"thaw:go": Run.front_now = "thaw"
		"thaw:block": Drop.live.say(ThawWords.LIES[who()])
		"thaw:grave": Drop.live.say(ThawWords.GRAVE_IS[who()])


# ---------------------------------------------------------------- what comes of it

static func meet() -> void:
	_d().state = "met"
	People.add("ilse", "first")
	Commission.start(ThawData.QUEST)
	Save.save()


## The first time you open the ice: from then on it is whoever it is.
static func choose(id: String) -> void:
	if state() != "met": return
	_d().merge({"state": "chosen", "who": id}, true)
	Save.save()


static func hurt() -> int:
	_d().light -= 1
	Save.save()
	return _d().light


## Out of the wall, or the light has gone out: either way they bring the block out.
static func out(alive: bool) -> void:
	_d().merge({"state": "out", "end": "alive" if alive else "dead"}, true)
	w.t = 0.0
	w.said = -1
	w.erase("ice")
	Save.save()


static func finish() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[ThawData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != ThawData.QUEST)
	Rules.gain_char_xp(ThawData.XP)
	var ok: bool = d.end == "alive"
	if ok: Karma.shift(ThawData.GOOD)
	Karma.word(ThawData.ZONE, "good" if ok else "bad", ThawData.WORD_GOOD if ok else ThawData.WORD_BAD)
	for id in ["ilse", "eskil"]: People.add(id, "first_%s%s" % [d.who, "" if ok else "_dead"])
	if ok: People.add(person(), "first_" + d.who)
	Sound.play("learn")
	Save.save()


static func now() -> String:
	var s := state()
	return T(ThawWords.STEPS[end() if s == "done" else "lost" if s == "woken" and end() == "dead" else s])


static func notes() -> Array:
	var W := ThawWords
	var s := state()
	var past := s in ["out", "woken", "done"]
	var out_ := [[W.N_WHO_IN[who()], true] if who() != "" else [W.N_WHO, false]]
	if _d().get("face", false) or past: out_.append([W.N_FACE, past])
	if who() in ["", "solveig"]: out_.append([W.N_CRACK, past])
	if _d().get("wet", false): out_.append([W.N_WET, true])
	if s == "done": out_.append([W.N_WALL, false])
	return out_


## From the test panel.
static func rehearse(world: GameWorld, what: String, how := "all") -> void:
	Save.d.quests.erase(ThawData.QUEST)
	Save.d.erase("first")
	Save.d.quests[DropData.QUEST] = {"state": "done", "n": 0}
	Save.d.drop = {"state": "done", "found": ["solveig", "yrsa", "carter", "osmund", "marte"], "paper": "known", "watch": true, "ticks": 1, "fish": "alive", "told": how}
	Save.d.troubles.frozenwell = {"state": "done", "at": 0, "el": "fire", "fit": "perfect", "look": ""}
	Run.trouble = {}
	var q := what.split(":")
	if what != "call": meet()
	if q.size() > 1:
		choose(q[1])
		if q[0] in ["out", "alive", "dead"]: out(q[0] != "dead")
		if q[0] in ["alive", "dead"]:
			_d().state = "woken"
			finish()
	world.enter_zone(ThawData.ZONE, sq([106.4, 61.4] if what == "call" else [90.6, 58.8] if q[0] in ["out", "met"] else [88.0, 55.6] if q[0] == "go" else [101.6, 62.0]))


# ---------------------------------------------------------------- drawing

func _process(_dt: float) -> void:
	queue_redraw()
	_words.queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null: return
	var s := Thaw.state()
	if Thaw._grave(): _filled(Thaw.sq(DropData.GRAVES[ThawData.GRAVE]))
	if s == "chosen": _buckets()
	if not (s == "out" or s == "woken"): return
	var p := Thaw.sq(ThawData.BLOCK)
	var k: float = clampf(Thaw.w.t / ThawData.MELTS, 0, 1) if s == "out" else 1.0
	# the wet round it
	var wet := PackedVector2Array()
	for i in 22: wet.append(p + Vector2.from_angle(i * TAU / 22) * Vector2(74, 52) * (.75 + .3 * k + .08 * sin(i * 2.7)))
	draw_colored_polygon(wet, Color(.32, .52, .64, .34 * minf(1, .3 + k)))
	if s == "out" or Thaw.end() == "dead": _lying(p, k)


## Whoever it is on the ground, and the ice there still is over them; a blanket, if there was nothing to be done.
func _lying(p: Vector2, k: float) -> void:
	var tex: Texture2D = load("res://assets/people/%s.png" % Thaw.person())
	draw_set_transform(p, -PI / 2 + .1, Vector2.ONE * Player.SPR * Vector2(1, 1.25))
	draw_texture(tex, Vector2(-71, -72), Color(.62, .82, .95).lerp(Color.WHITE, k))
	draw_set_transform(Vector2.ZERO)
	if Thaw.end() == "dead" and k >= 1:
		var c := PackedVector2Array()
		for q in [[-44, -24], [-10, -29], [36, -25], [47, -4], [42, 23], [4, 28], [-40, 25], [-50, 2]]: c.append(p + Vector2(q[0], q[1]))
		draw_colored_polygon(c, Color("#7a4a52"))
		draw_polyline(c + PackedVector2Array([c[0]]), Color("#22161c"), 3, true)
		for i in 3: draw_line(c[0].lerp(c[6], .25 + i * .25) + Vector2(6, 0), c[2].lerp(c[4], .25 + i * .25) - Vector2(6, 0), Color("#96626a"), 2, true)
		return
	if k >= 1: return
	var ice := PackedVector2Array()
	for q in [[-58, -30], [-20, -42], [40, -38], [62, -12], [56, 26], [10, 40], [-46, 34], [-66, 4]]: ice.append(p + Vector2(q[0], q[1]) * lerpf(1.0, .66, k))
	var shade := PackedVector2Array()
	for q in ice: shade.append(q + Vector2(6, 8))
	draw_colored_polygon(shade, Color(.05, .12, .2, .22 * (1 - k)))
	draw_colored_polygon(ice, Color(.66, .88, .96, .62 * (1 - k)))
	draw_polyline(ice + PackedVector2Array([ice[0]]), Color(.10, .20, .28, 1 - k), 3, true)
	draw_line(ice[7].lerp(ice[0], .4) + Vector2(10, 4), ice[1] + Vector2(8, 9), Color(1, 1, 1, .8 * (1 - k)), 3, true)


## The buckets that go from hand to hand, full one way and empty the other.
func _buckets() -> void:
	var at := []
	for id in ThawData.ROW: if id != "eskil" and Thaw.helps(id) and Run.people.has(id): at.append(Run.people[id].at)
	if at.size() < 2: return
	for i in at.size() - 1:
		var k := fmod(Run.time / 1.6 + i * .37, 1.0)
		AshArt.put(self, "rime/pail", at[i + 1].lerp(at[i], smoothstep(.1, .9, k)) + Vector2(0, 16), .2, .7)


func _filled(p: Vector2) -> void:
	var q := PackedVector2Array()
	for i in 20: q.append(p + Vector2.from_angle(i * TAU / 20) * Vector2(21, 40) * (1 + .07 * sin(i * 3.1)))
	draw_colored_polygon(q, Color("#5c4a40"))
	draw_polyline(q + PackedVector2Array([q[0]]), Color("#241b1c"), 3, true)
	for i in 9: draw_circle(p + Vector2(sin(i * 4.1) * 13, -28 + i * 7), 3.4, Color("#77614f"), true, -1, true)
	var top := p + Vector2(0, -44)
	draw_line(top + Vector2(-15, 0), top + Vector2(15, 0), Color("#241b1c"), 13, true)
	draw_line(top + Vector2(-13, 0), top + Vector2(13, 0), Color("#a07a50"), 8, true)
	if Thaw.who() == "carter":
		draw_circle(top + Vector2(0, 9), 6, Color("#241b1c"), true, -1, true)
		draw_circle(top + Vector2(0, 9), 4, Color("#d9b04e"), true, -1, true)


func _draw_words() -> void:
	if Run.quiet or Run.P == null or get_parent() != Run.zone: return
	if Run.talk_to.begins_with("thaw:"): Look.wtext(_words, Look.BODY, 14, tr(Thaw.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))
	var s := Thaw.state()
	var her = Run.people.get("ilse")
	if s == "" and Thaw.calls() and her != null and Run.talk_to == "" and Run.P.position.distance_to(her.at) < 900 and Run.P.position.distance_to(her.at) > 120: return TroubleLayer.bubble_on(_words, her.at + Vector2(0, -40), tr(ThawWords.CRY), 1.0)
	var p := Thaw.sq(ThawData.BLOCK)
	if s == "out":
		var i := clampi(int(Thaw.w.t / (ThawData.MELTS / 3)), 0, 2)
		var id: String = ["leif", "anders", "ilse"][i]
		if Run.people.has(id): TroubleLayer.bubble_on(_words, Run.people[id].at + Vector2(0, -40), tr(ThawWords.WAITING[i]), 1.0)
	elif s == "woken" and Thaw.end() == "alive" and Run.talk_to == "":
		Thaw.w.t += get_process_delta_time()
		var two: Array = ThawWords.WAKES[Thaw.who()]
		TroubleLayer.bubble_on(_words, p + Vector2(0, -44), tr(two[0 if Thaw.w.t < ThawData.MELTS + ThawData.SPEAKS else 1]), 1.0)

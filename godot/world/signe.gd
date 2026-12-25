class_name Signe
extends Node2D
## "Three and one", the quarry's fourth quest (v0.120, docs/zona-cantera-misiones.md §4; places and numbers in SigneData, words in
## SigneWords, who says what in SigneTalk): what became of Thora's sister. Four went down to raise the mine's weights and three came up.
## The board in the mine, the chalk by her counterweight, and the covered gallery: three lamps, a door barred from outside, and her.
## Who you tell, and what, decides how the row lives with it; some days later they clear the north, and what you kept quiet comes out.
##
## Save.d.signe: state "" (not asked), "asked", "paid" (all of it is done); board, chalk: what you have looked at; rook: he told you;
## door: the bar is off; met, tag: you have seen her, and have her tag and her lamp; told "", "none" (only that her weight was up),
## "thora", "dunstan", "lamp"; quick: "truth" or "lie" (to Dunstan); at: when you told it; north: they have cleared it; heard: Thora has
## spoken to you of what they found; cold: she wants nothing more to do with you; out: Dunstan is gone from the row.

const T := SigneData.T
## The gallery's door while you are there: {zone, body, k: how open, ang, guide, st}; and what is thought or read, over you.
static var w := {}
static var live: Signe = null
static var _world: GameWorld = null
static var _full = null
var _over: Node2D
var _words: Node2D
var _say := {}


static func tt(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * T
static func _d() -> Dictionary:
	var d = Save.d.get("signe")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.signe = {}
	Save.d.signe.merge({"state": "", "offered": false, "board": false, "chalk": false, "rook": false, "door": false, "met": false, "tag": false, "told": "", "quick": "", "at": 0.0, "north": false, "heard": false, "cold": false, "out": false, "guide": false})
	_full = Save.d.signe
	return Save.d.signe
static func _g(k: String, or_: Variant) -> Variant: return Save.d.signe.get(k, or_) if Save.d.get("signe") is Dictionary else or_
static func state() -> String: return _g("state", "")
static func told() -> String: return _g("told", "")
static func tag() -> bool: return _g("tag", false)
static func cold() -> bool: return _g("cold", false)
## They have cleared the two falls that cut off the high step in the north.
static func cleared() -> bool: return _g("north", false)
## Dunstan doesn't live in the row any more.
static func gone() -> bool: return _g("out", false)
static func on() -> bool: return live != null and is_instance_valid(live) and Run.zone != null and live.get_parent() == Run.zone
static func inside() -> bool: return on() and Run.zone.id == SigneData.ZONE and not w.is_empty()
static func due() -> bool: return Colossus.works() and state() == ""
## What beats under the mine has gone quiet.
static func still() -> bool: return Save.d.seals.has("stone")
static func days() -> float: return (Save.d.played - float(_g("at", 0.0))) / KarmaData.DAY
## She has been carried out, and has her stone by the trench.
static func buried() -> bool: return told() == "thora" and gone() or told() == "dunstan" and days() >= SigneData.MORNING or cleared() and _g("heard", false) and told() != "none"
## Dunstan told it himself, and works three steps from her.
static func beside() -> bool: return told() == "dunstan" and days() >= SigneData.MORNING
## They have found the gallery, and what you said (or didn't) doesn't match it.
static func waits() -> bool: return cleared() and not _g("heard", false) and (told() in ["none", "lamp"] or _g("quick", "") == "lie")


## What the days have brought, before the map is laid (QuarryWorks.on_map).
static func time_passes() -> void:
	if not Save.d.get("signe") is Dictionary or told() == "": return
	var d := _d()
	if told() == "thora" and days() >= SigneData.EVENING: d.out = true
	if not d.north and days() >= (SigneData.CLEARS_IF_NOT if told() == "none" else SigneData.CLEARS): d.north = true


## Where somebody of the row is now, in place of their usual post ([] if nowhere else).
static func post(id: String) -> Array:
	if id == "dunstan": return SigneData.OLD if gone() else SigneData.BESIDE if beside() else []
	return SigneData.WAITS if id == "thora" and waits() else []


static func lay(world: GameWorld, zone: Zone) -> void:
	live = null
	_world = world
	w = {}
	if not zone.id in [QuarryData.ZONE, SigneData.ZONE, "deep1"]: return
	# (what hangs from your belt, for whoever had already taken their half of the crate)
	if OpenDoor.state() == "done" and OpenDoor._d().half == "taken": Artifacts.give("heartbeat")
	live = Signe.new()
	live.name = "Signe"
	zone.add_child(live)
	# (if you left her in there, she comes back out to the road)
	if zone.id == QuarryData.ZONE and _g("guide", false): _d().guide = false
	if zone.id == QuarryData.ZONE and buried(): Deep._disc(zone, sq(SigneData.GRAVE), 15, Zone.L_WALK)
	if zone.id != SigneData.ZONE: return
	w = {"world": world, "zone": zone, "k": 1.0 if _d().door else 0.0, "c": sq(SigneData.DOOR), "ang": deg_to_rad(SigneData.DOOR[2]), "body": null, "near": false, "guide": false, "st": 0.0}
	if not _d().door: w.body = Quarry._solid(zone, w.c, w.ang, Vector2(SigneData.DOOR_W * T, 18))
	for q in SigneData.LAMPS: Deep._disc(zone, sq([q[1], q[2]]), 8, Zone.L_WALK)
	for i in 5: Deep._disc(zone, sq(SigneData.FALL) + Vector2((i - 2) * 40, 0), 30, Zone.L_WALK | Zone.L_MAGIC)
	if not buried(): Deep._disc(zone, sq(SigneData.SHE), 15, Zone.L_WALK)
	if _d().guide: _with_thora(world)


## They found it without you: she takes you there, and it is you who opens the door.
static func _with_thora(world: GameWorld) -> void:
	w.guide = true
	var m := Mates.add(world, Mate.make("thora", sq(SigneData.GUIDE), load("res://assets/people/quarry/thora.png"), 5))
	m.look = deg_to_rad(SigneData.GUIDE[2])
	m.brave = 1


static func door() -> Array:
	var u := Vector2.from_angle(w.ang)
	return [w.c - u * SigneData.DOOR_W * T / 2, u]


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or Run.P.storey != 0: return ""
	var z := Run.zone.id
	if z == "deep1":
		if p.distance_to(sq(SigneData.BOARD)) < SigneData.NEAR: return "signe:board"
		return "signe:chalk" if p.distance_to(sq(SigneData.CHALK)) < SigneData.NEAR + 14 else ""
	if z == QuarryData.ZONE:
		if p.distance_to(outside()) < 58: return "signe:in"
		if buried() and p.distance_to(sq(SigneData.GRAVE)) < 54: return "signe:grave"
		if state() == "paid" and p.distance_to(sq(SigneData.CRATE)) < 60: return "signe:crate"
		return "signe:lamp" if lamp_hangs() and p.distance_to(lamp()) < 50 else ""
	if w.k <= 0 and p.distance_to(w.c) < 74: return "signe:bar"
	if w.k >= 1 and not buried() and p.distance_to(sq(SigneData.SHE)) < 60: return "signe:she" if not _d().met else "signe:take" if not _d().tag and not w.guide else ""
	if w.k >= 1 and p.distance_to(marks()) < 66: return "signe:marks"
	for q in SigneData.LAMPS: if p.distance_to(sq([q[1], q[2]])) < 52: return "signe:lamp:" + q[0]
	return ""
static func outside() -> Vector2:
	var m: Array = Quarry._quest().covered
	return Vector2(m[0], m[1]) + Vector2.from_angle(deg_to_rad(m[2])) * T * 2.4
## Where the leaf ends once it is open: the marks are on that face.
static func marks() -> Vector2: return door()[0] + Vector2.from_angle(w.ang + PI * .54) * SigneData.DOOR_W * T * .55
static func lamp() -> Vector2: return QuarryHomes.at("thora", SigneData.LAMP)
static func lamp_hangs() -> bool: return told() == "lamp" and not _g("heard", false)


static func prompt(what: String) -> String:
	match what:
		"signe:in": return SigneWords.IN
		"signe:bar": return SigneWords.BAR
		"signe:take": return SigneWords.TAKE
	return SigneWords.LOOK


static func use(what: String) -> void:
	if not on(): return
	var d := _d()
	match what:
		"signe:in": return _world.enter_zone(SigneData.ZONE, sq(SigneData.SPAWN))
		"signe:bar": return _open()
		"signe:take": return _take()
		"signe:board":
			d.board = true
			live.say(SigneWords.BOARD_FOUR if buried() else SigneWords.BOARD)
		"signe:chalk":
			d.chalk = true
			live.say(SigneWords.CHALK)
		"signe:she":
			d.met = true
			live.say(SigneWords.SHE)
		"signe:marks": live.say(SigneWords.MARKS + ("|" + SigneWords.NOBODY if buried() else ""))
		"signe:grave": live.say(SigneWords.GRAVE)
		"signe:crate": live.say(SigneWords.CRATE)
		"signe:lamp": live.say(SigneWords.LAMP)
		_: live.say(SigneWords.LAMPS[what.get_slice(":", 2)])
	Save.save()


static func _open() -> void:
	w.k = .001
	_d().door = true
	if w.body != null: w.body.queue_free()
	w.body = null
	Sound.play("hit_plant", w.c, -2, .6)
	Sound.play("door_open", w.c, 3, .55)
	Sound.play("creak", w.c, 0, .6)
	Save.save()


static func _take() -> void:
	_d().tag = true
	Sound.play("latch", sq(SigneData.SHE), -4, 1.3)
	Run.toast(tt(SigneWords.TAKEN), Color("#ffd9a0"))
	Save.save()


# ---------------------------------------------------------------- what you tell, and what comes of it

static func begin() -> void:
	_d().state = "asked"
	Commission.start(SigneData.QUEST)
	if not OpenDoor.end() == "deal": Artifacts.give("canary")
	Save.save()


## who: "none", "lamp", "thora" or "dunstan" (and to him, "truth" or "lie").
static func tell(who: String, quick := "") -> void:
	var d := _d()
	if d.told == "": Rules.gain_char_xp(SigneData.XP)
	d.told = who
	d.quick = quick
	d.at = Save.d.played
	Karma.shift(SigneData.KARMA[quick if quick != "" else who])
	People.add("dunstan" if who == "dunstan" else "thora", "signe_" + (quick if quick != "" else who))
	Save.save()


static func pay() -> void:
	_d().state = "paid"
	Save.d.quests[SigneData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SigneData.QUEST)
	var xp: int = Quests.def(SigneData.QUEST).xp
	Rules.gain_char_xp(xp)
	Karma.word(QuarryData.ZONE, "good", 8.0)
	Run.toast(tt("Reward: +{xp} experience.").format({"xp": xp}), Color("#ffd76a"))
	Save.save()


## She has seen the door by herself, and knows what you didn't tell her. Whatever was left between you is closed.
static func turn_cold() -> void:
	var d := _d()
	d.heard = true
	d.cold = true
	d.out = d.out or d.told == "lamp"
	d.state = "paid" if d.state == "paid" else "cold"
	if Save.d.quests.has(SigneData.QUEST): Save.d.quests[SigneData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SigneData.QUEST)
	Karma.word(QuarryData.ZONE, "bad", SigneData.COLD)
	People.add("thora", "signe_cold")
	QuarryHomes.doors()
	Save.save()


static func go_with_her() -> void:
	_d().guide = true
	_world.enter_zone(SigneData.ZONE, sq(SigneData.GUIDE_YOU))


## You carry her out between the two of you.
static func carried() -> void:
	var d := _d()
	d.merge({"guide": false, "met": true, "tag": true, "door": true, "heard": true, "told": "thora", "out": true}, true)
	d.at = Save.d.played
	People.add("thora", "signe_carried")
	Save.save()
	_world.enter_zone(QuarryData.ZONE, sq(SigneData.GRAVE) + Vector2(20, 74))


static func now() -> String:
	var d := _d()
	if waits() and d.told == "none": return SigneWords.STEPS.door
	if d.told == "" or (d.told == "none" and d.tag and not d.heard): return SigneWords.STEPS.tag if d.tag else SigneWords.STEPS.ask
	return SigneWords.STEPS.pay if still() else SigneWords.STEPS.heart


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	if Run.zone.id == QuarryData.ZONE:
		# (she steps in front of you, wherever you are going)
		if waits() and Run.talk_now.is_empty() and not live.has_meta("met"):
			var m := Mates.by("thora")
			if m != null and m.position.distance_to(Run.P.position) < 170:
				live.set_meta("met", true)
				m.look = (Run.P.position - m.position).angle()
				Run.talk_now = {"npc": "thora", "at": Run.time + .1}
		return
	if not inside(): return
	if w.k > 0 and w.k < 1: w.k = minf(1, w.k + dt / 1.5)
	if w.k <= 0 and not w.near and Run.P.position.distance_to(w.c) < 100:
		w.near = true
		live.say(SigneWords.BARRED)
	if w.guide: _guide(dt)


static func _guide(dt: float) -> void:
	w.st += dt
	var m := Mates.by("thora")
	if m == null or not Run.talk_now.is_empty(): return
	if w.k <= 0:
		if not w.has("asked") and w.st > 1.6:
			w.asked = true
			Run.talk_now = {"npc": "thora", "at": Run.time}
		return
	if w.k < 1: return
	# she goes in, and stands before her
	var at := sq(SigneData.SHE) + Vector2(-34, 58)
	m.home = at
	if m.position.distance_to(at) < 34 and not w.has("saw") and Run.P.position.distance_to(at) < 210:
		w.saw = true
		m.look = (sq(SigneData.SHE) - m.position).angle()
		Run.talk_now = {"npc": "thora", "at": Run.time + 1.2}


## [[a, b, reach, strength]] for the dark (Forge.Dark): you, the way out, and Signe's lamp in Thora's hand if she is there.
static func lights() -> Array:
	var P: Vector2 = Run.P.position
	var out := sq(SigneData.WAY[-1])
	var l: Array = [[P, P, 330.0, -1.0], [out, out, 380.0, -.85]]
	if w.guide and Mates.by("thora") != null:
		var m := Mates.by("thora")
		l.append([m.position, m.position, 260.0, .55])
	return l + Hearth.lights()


## From the test panel, or a test: Thora about to ask; the gallery, with it all still to be found; her tag in your hand, before Thora;
## and what came of it, some days later, by what you told ("thora", "truth", "lie", "lamp", "none").
static func rehearse(world: GameWorld, what: String) -> void:
	Colossus.rehearse(world, "works")
	Save.d.signe = {}
	var d := _d()
	if what == "ask": return world.enter_zone(QuarryData.ZONE, Colossus.sq(ColossusData.WORK.thora) + Vector2(-20, 90))
	begin()
	if what == "gallery": return world.enter_zone(SigneData.ZONE, sq(SigneData.SPAWN))
	d.merge({"chalk": true, "door": true, "met": true, "tag": true}, true)
	if what == "tag": return world.enter_zone(QuarryData.ZONE, Colossus.sq(ColossusData.WORK.thora) + Vector2(-20, 90))
	if what == "none": d.merge({"door": false, "met": false, "tag": false}, true)
	tell("dunstan" if what in ["truth", "lie"] else what, what if what in ["truth", "lie"] else "")
	d.at = Save.d.played - (SigneData.CLEARS + .1) * KarmaData.DAY
	if waits_soon(what): return world.enter_zone(QuarryData.ZONE, Vector2(WorldData.ZONES.quarry.spawn[0], WorldData.ZONES.quarry.spawn[1]))
	world.enter_zone(QuarryData.ZONE, Colossus.sq(ColossusData.WORK.thora) + Vector2(-20, 90))
static func waits_soon(what: String) -> bool: return what in ["none", "lamp", "lie"]


# ---------------------------------------------------------------- how it looks

func _ready() -> void:
	z_index = 1
	for spec in [["_over", 5], ["_words", 8]]:
		var n := Node2D.new()
		n.z_index = spec[1]
		n.z_as_relative = false
		add_child(n)
		set(spec[0], n)
	_over.draw.connect(_draw_over)
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)


## What you see or read, over your head: some of it in two breaths ("|").
func say(s: String) -> void: _say = {"text": s.split("|"), "t": 0.0}


func _process(dt: float) -> void:
	if not _say.is_empty():
		_say.t += dt
		var long: float = 3.2 + _say.text[0].length() * .045
		if _say.t > long or (_say.t > 2.6 and Run.P.move != Vector2.ZERO):
			_say.text.remove_at(0)
			_say.t = 0.0
			if _say.text.is_empty(): _say = {}
	queue_redraw()
	_over.queue_redraw()
	_words.queue_redraw()


static func put(ci: CanvasItem, n: String, at: Vector2, a := 0.0, k := 1.0, tone := Color.WHITE) -> void:
	var t := Quarry.pic(n)
	ci.draw_set_transform(at, a, Vector2.ONE * k * T / 64.0)
	ci.draw_texture(t, -t.get_size() / 2, tone)
	ci.draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if get_parent() != Run.zone: return
	match Run.zone.id:
		"deep1": _draw_mine()
		QuarryData.ZONE: _draw_hill()
		SigneData.ZONE: _draw_gallery()


func _draw_mine() -> void:
	# the board, leaning on the rock: four hooks, and the tags that came back
	draw_set_transform(Signe.sq(SigneData.BOARD), deg_to_rad(SigneData.BOARD[2]))
	draw_rect(Rect2(-44, -8, 92, 24), Color(0, 0, 0, .35))
	draw_rect(Rect2(-46, -12, 92, 22), Color("#17100a"))
	draw_rect(Rect2(-44, -10, 88, 18), Color("#6a4a2a"))
	draw_line(Vector2(-44, -1), Vector2(44, -1), Color("#4a3218"), 1.4)
	for i in 4:
		var x := -33.0 + i * 22
		draw_circle(Vector2(x, -4), 2.2, Color("#17100a"))
		if i == 0 and not Signe.buried(): continue
		draw_circle(Vector2(x + 1, 6), 6.2, Color("#17100a"))
		draw_circle(Vector2(x + 1, 6), 4.6, Color("#c9a35a"))
		draw_circle(Vector2(x + 1, 3.6), 1.2, Color("#17100a"))
	# and her name, by the weight that was hers
	draw_set_transform(Signe.sq(SigneData.CHALK), deg_to_rad(SigneData.CHALK[2]))
	Look.wtext(self, Look.BODY_BOLD, 15, "SIGNE", Vector2(0, 0), Color("#e8e4da", .82))
	for q in [[-24.0, 9.0, 24.0, 7.0], [-22.0, 11.0, 20.0, 9.5]]: draw_line(Vector2(q[0], q[1]), Vector2(q[2], q[3]), Color("#e8e4da", .6), 1.8, true)
	draw_set_transform(Vector2.ZERO)


func _draw_hill() -> void:
	if Run.P == null: return
	var m: Array = Quarry._quest().covered
	var turn := deg_to_rad(m[2]) - PI / 2
	Signe.put(self, "covered", Vector2(m[0], m[1]) + Vector2(0, T * .5).rotated(turn), turn)
	if Signe.buried(): Signe.put(self, "grave", Signe.sq(SigneData.GRAVE), .1)
	if Signe.state() == "paid":
		for n in ["ore-full", "ore-lid"]: Signe.put(self, n, Signe.sq(SigneData.CRATE) + (Vector2(34, 22) if n == "ore-lid" else Vector2.ZERO), deg_to_rad(SigneData.CRATE[2]) + (.5 if n == "ore-lid" else 0.0))
	if Signe.gone():
		# where he sleeps now: his fire, his blanket and the pot that somebody brings
		var c := Signe.sq(SigneData.OLD)
		draw_set_transform(c + Vector2(-40, 34), .2)
		draw_rect(Rect2(-17, -36, 38, 76), Color(0, 0, 0, .25))
		draw_rect(Rect2(-20, -40, 40, 78), Color("#1c1712"))
		draw_rect(Rect2(-18, -38, 36, 74), Color("#6d6048"))
		for i in 3: draw_line(Vector2(-18, -20 + i * 20), Vector2(18, -20 + i * 20), Color("#544934"), 3)
		draw_set_transform(Vector2.ZERO)
		var f := Signe.sq(SigneData.OLD_FIRE)
		Signe.put(self, "fire", f, 0, .8)
		var g := .75 + .25 * sin(Run.time * 5)
		for i in 3: draw_circle(f, 30 + 16 * i, Color(1, .55, .2, .05 * g))
		for i in 6:
			var k := fmod(Run.time * 1.1 + i * .37, 1.0)
			draw_circle(f + Vector2(sin(i * 2.1 + Run.time * 3) * 5, 3 - k * 15), (1 - k) * 6, Color(1, .4 + .4 * (1 - k), .12, (1 - k) * .8))
	if Signe.lamp_hangs():
		var p := Signe.lamp()
		var g := .85 + .15 * sin(Run.time * 2.3)
		for i in 5: draw_circle(p, 14 + 15 * i, Color(1, .74, .34, .06 * g))
		Signe.put(self, "lamp-lit", p, .5)


func _draw_gallery() -> void:
	# where the roof came down behind her
	for i in 9: MineArt.pic(self, "heap-%d" % (1 + i % 3), Signe.sq(SigneData.FALL) + Vector2((i % 5 - 2) * 40.0, -34.0 + 40 * floorf(i / 5.0) - 18 * Effects.hh(i * 3.3)), Effects.hh(i * 2.7) * TAU, .8 + .3 * Effects.hh(i))
	if not Signe.buried():
		draw_set_transform(Signe.sq(SigneData.SHE), PI + .12, Vector2.ONE * Player.SPR)
		draw_texture(bones(), Vector2(-71, -72), Color(.8, .78, .76))
		draw_set_transform(Vector2.ZERO)
		# the hammer across her knees, and the fourth lamp
		var h := Signe.sq(SigneData.SHE) + Vector2(1, 19)
		draw_line(h + Vector2(-17, 3), h + Vector2(15, -2), Color("#17100a"), 6)
		draw_line(h + Vector2(-16, 3), h + Vector2(14, -2), Color("#8a6238"), 3)
		draw_rect(Rect2(h + Vector2(11, -10), Vector2(9, 15)), Color("#17100a"))
		draw_rect(Rect2(h + Vector2(12.5, -8.5), Vector2(6, 12)), Color("#7a7f86"))
		if not Signe.tag(): Signe.put(self, "lamp-out", Signe.sq(SigneData.SHE) + Vector2(-34, 8), .8)
	for q in SigneData.LAMPS:
		var p := Signe.sq([q[1], q[2]])
		draw_circle(p + Vector2(0, -10), 2.4, Color("#17100a"))
		Signe.put(self, "lamp-out", p, 1.57)
	_draw_door()


static var _she: Texture2D = null
static func bones() -> Texture2D:
	if _she == null: _she = load("res://assets/people/quarry/signe.png")
	return _she


## Oak planks, with the bar in its brackets on this side; open, it lies back along the wall, with what is cut into its other face.
func _draw_door() -> void:
	var at: Array = Signe.door()
	var W: float = SigneData.DOOR_W * T
	var k := smoothstep(0, 1, w.k)
	draw_set_transform(at[0], w.ang + k * PI * .54)
	draw_rect(Rect2(3, -5, W, 18), Color(0, 0, 0, .4))
	draw_rect(Rect2(0, -9, W, 17), Color("#140d07"))
	draw_rect(Rect2(2, -7, W - 4, 13), Color("#5c4026"))
	for i in 7: draw_line(Vector2(W * (i + 1) / 8, -7), Vector2(W * (i + 1) / 8, 6), Color("#3a2715"), 2)
	for x in [W * .14, W * .86]: draw_rect(Rect2(x - 4, -9, 8, 17), Color("#3a3c42"))
	if w.k > 0:
		# (three and one, three and one)
		for i in 9:
			for j in 4: draw_line(Vector2(24 + i * 14 + j * 2.6 + (2.4 if j == 3 else 0.0), -9), Vector2(24 + i * 14 + j * 2.6 + (2.4 if j == 3 else 0.0), -4 - 2 * (i % 2)), Color("#d8bc8c", .9), 1.2)
	draw_set_transform(at[0], w.ang)
	if w.k <= 0:
		draw_rect(Rect2(-6, 9, W + 12, 11), Color("#140d07"))
		draw_rect(Rect2(-4, 11, W + 8, 7), Color("#7d5830"))
		for x in [W * .22, W * .78]: draw_rect(Rect2(x - 4, 6, 8, 17), Color("#4a4d54"))
	else:
		draw_set_transform(at[0] + Vector2(W * .62, 62), 1.1)
		draw_rect(Rect2(-W * .5, -4, W, 12), Color(0, 0, 0, .3))
		draw_rect(Rect2(-W * .5, -7, W, 11), Color("#140d07"))
		draw_rect(Rect2(-W * .5 + 2, -5, W - 4, 7), Color("#7d5830"))
	draw_set_transform(Vector2.ZERO)


## While it is shut, nothing is seen of what there is behind it.
func _draw_over() -> void:
	if not Signe.inside() or get_parent() != Run.zone or w.k >= 1: return
	var y: float = w.c.y - 12
	# (it ends at the door, and to its sides, where there is only rock, it goes up and away little by little)
	var dark := Color(.02, .016, .014, 1 - w.k)
	var none := Color(dark, 0)
	var edge := func(x: float) -> Vector2:
		var off := maxf(0, absf(x - w.c.x) - 100)
		return Vector2(y - 26 - off * .5, y - 2 + minf(off * .9, 70) - off * .5)
	var x := 0.0
	while x < Run.zone.size.x:
		var a: Vector2 = edge.call(x)
		var b: Vector2 = edge.call(x + 32)
		_over.draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 32, 0), Vector2(x + 32, maxf(1, b.x)), Vector2(x, maxf(1, a.x))]), dark)
		_over.draw_polygon(PackedVector2Array([Vector2(x, maxf(1, a.x)), Vector2(x + 32, maxf(1, b.x)), Vector2(x + 32, maxf(2, b.y)), Vector2(x, maxf(2, a.y))]), PackedColorArray([dark, dark, none, none]))
		x += 32


func _draw_words() -> void:
	if Run.quiet: return
	if not _say.is_empty() and Run.P != null:
		TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), tr(_say.text[0]), minf(1, _say.t * 5))
		return
	if Run.talk_to.begins_with("signe:"): Look.wtext(_words, Look.BODY, 13, tr(Signe.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

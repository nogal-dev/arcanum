class_name QuarryHomes extends Node2D
## The row's houses from the inside (v0.117): barred while the creatures are at the barrier's gate, open once it stands at the pit.
## In each one a pot on the fire, whose bowl is worth a rest, and one thing to look at. When the barrier went down with
## two carts or one, Dunstan's front door is part of it, and a blanket hangs in its place. Berit hangs the washing out again.
## Numbers and places in data/quarry_data.gd, words in data/quarry_words.gd.

static var live: QuarryHomes = null
var _say := {}
var _words: Node2D


static func on() -> bool: return live != null and is_instance_valid(live) and Run.zone != null and live.get_parent() == Run.zone
static func open_() -> bool: return Quarry.state() == "held" and Save.d.quests.get(QuarryData.QUEST, {}).get("state", "") == "done"
static func at(house: String, q: Array) -> Vector2: return Settle.spot(QuarryData.ZONE, house, q[0], q[1])


static func lay(zone: Zone) -> void:
	live = null
	if zone.id != QuarryData.ZONE: return
	live = QuarryHomes.new()
	live.name = "QuarryHomes"
	zone.add_child(live)
	doors()


func _ready() -> void:
	z_index = 1
	_words = Node2D.new()
	_words.z_index = 8
	_words.z_as_relative = false
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)
	add_child(_words)


## Barred or not, as things stand (also when you are given the run of them).
static func doors() -> void:
	for d in Settle.doors:
		if not QuarryData.HOUSES.has(d.home): continue
		if d.home == "dunstan" and Quarry.state() == "held" and int(Quarry._d().carts) < 3:
			d.hang()
			continue
		d.locked = not open_() or Signe.cold()
		d.say = SigneWords.SHUT if Signe.cold() else QuarryWords.BARRED
	if on(): live.queue_redraw()


## Which house p is in, or "".
static func inside(p: Vector2) -> String:
	for id in QuarryData.HOUSES:
		var h := Settle.town_house(QuarryData.ZONE, id)
		var q := Settle.way(h).affine_inverse() * p
		if h.wings.any(func(r): return Rect2(r[0], r[1], r[2], r[3]).has_point(q)): return id
	return ""


static func near(p: Vector2) -> String:
	if not on(): return ""
	var id := inside(p)
	if id == "": return ""
	var pot := p.distance_to(at(id, QuarryData.HOUSES[id].pot))
	var look := p.distance_to(at(id, QuarryData.HOUSES[id].look))
	if minf(pot, look) > 66: return ""
	return ("quarry:pot:" if pot < look else "quarry:look:") + id


static func words(id: String) -> String:
	var out := ""
	for q in QuarryWords.LOOKS[id]: if q[0] == "" or (q[0] == "whole" and Quarry.mouth("east") == "whole"): out = q[1]
	# who isn't there any more is noticed first
	var gone: int = ["roald", "merrin", "aila"].filter(func(x): return OpenDoor.fell(x)).size()
	if id == "old" and OpenDoor.fell("ansel"): return DoorWords.LOOKS.old_dead
	if id == "thora" and gone > 0: return DoorWords.LOOKS.thora_dead if gone == 1 else DoorWords.LOOKS.thora_two
	if id == "dunstan" and Signe.gone(): return SigneWords.EMPTY
	if id == "dunstan" and OpenDoor.end() in ["unseen", "seen"]: return DoorWords.LOOKS.dunstan_seen
	return out


static func use(what: String) -> void:
	if not on(): return
	var id := what.get_slice(":", 2)
	if what.get_slice(":", 1) == "look":
		live._say = {"text": live.tr(words(id)), "t": 0.0}
		return
	var d := Quarry._d()
	if Save.d.played - float(d.get("ate", -1e9)) < KarmaData.DAY:
		live._say = {"text": live.tr(QuarryWords.FULL), "t": 0.0}
		return
	d.ate = Save.d.played
	Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + QuarryData.BOWL)
	Run.P.hp = Run.P.max
	Run.toast(live.tr(QuarryWords.BOWL).format({"m": roundi(Save.d.rested / 60)}), Color("#ffe9a8"))
	Sound.play("ui_click", Run.P.position, -2, .7)
	Save.save()


func _process(dt: float) -> void:
	if not _say.is_empty():
		_say.t += dt
		if _say.t > 7 or (_say.t > .6 and Run.P.move != Vector2.ZERO and _say.t > 2.5): _say = {}
	_words.queue_redraw()


func _draw() -> void:
	if Quarry.state() != "held": return
	var t := Quarry.pic("washing")
	var i := 0
	for q in [QuarryData.WASHING] + DoorData.WASHING.slice(0, OpenDoor.families()):
		draw_set_transform(Vector2(q[0], q[1]) * QuarryData.T, deg_to_rad(q[2]), Vector2(1 if i == 0 else -1, 1) * QuarryData.T / 64.0)
		draw_texture(t, -t.get_size() / 2)
		i += 1
	draw_set_transform(Vector2.ZERO)


func _draw_words() -> void:
	if Run.quiet: return
	if not _say.is_empty():
		if _say.t > 0: TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), _say.text, minf(1, _say.t * 5))
		return
	var pot := Run.talk_to.begins_with("quarry:pot:")
	if not pot and not Run.talk_to.begins_with("quarry:look:"): return
	Look.wtext(_words, Look.BODY, 13, tr(QuarryWords.EAT if pot else HomeData.LOOK).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

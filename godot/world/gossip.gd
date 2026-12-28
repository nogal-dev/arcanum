class_name Gossip
extends Node2D
## What is said and written about the place (v0.109, docs/rumores.md, words in RumourData): nameless people who stand
## talking in the streets and tell each other a rumour as you pass, the tables of the Lit Lamp when you sit by its fire,
## and the papers lying about. They only speak to each other, and only the ones you are next to.
##
## You learn a rumour when the line with the news is said and you are near enough. Walk off before, and you don't; they
## will tell it again. Where the place doesn't trust you they stop as you come near; where it likes you, they tell you.

static var _me: Gossip = null

## The people standing about: {at, who: [sprite, sprite], talk, i, t, rest}. talk: {lines, key, id, mine: said to you}.
var _pairs: Array = []
var _papers: Array = []
var _tables: Array = []
## Sitting by the fire: {t, left: talks still to come}; empty when you are not.
var _sitting := {}
var _lean := Vector2.ZERO
var _talk := {}  # the talk going on: {a, b (sprites), lines, key, id, i, t, inn}
var _last := ""  # the last small talk, so as not to say it twice running
var _bubbles: Node2D


static func lay(zone: Zone) -> void:
	_me = null
	var id: String = zone.def.id
	var papers := RumourData.PAPERS.filter(func(p): return p.zone == id and not p.get("chest", false) and not Save.d.get("papers", []).has(p.id))
	if not RumourData.SPOTS.has(id) and papers.is_empty(): return
	var n := Gossip.new()
	n.name = "Gossip"
	n.z_index = 2      # with the people
	n._papers = papers
	_me = n
	var looks: Array = RumourData.LOOKS.get(id, [])
	var spots: Array = RumourData.SPOTS.get(id, [])
	for k in spots.size():
		var at := _at(spots[k])
		var turn: float = spots[k][2] if spots[k] is Array else spots[k].turn + Settle.lean(id, spots[k].house)
		var d := Vector2.from_angle(turn) * 31.0
		n._pairs.append({"at": at, "storey": _storey(spots[k]), "who": [n._person(looks[(k * 2) % looks.size()], at - d, turn), n._person(looks[(k * 2 + 1) % looks.size()], at + d, turn + PI)], "rest": 0.0})
	if id == RumourData.FIRE.zone:
		for t in RumourData.TABLES: n._tables.append(n._person(t[0], Vector2(t[1][0], t[1][1]) * RumourData.T, t[2]))
	zone.add_child(n)


func _person(look: String, at: Vector2, facing: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(Townsfolk.DIR + look + ".png")
	s.centered = false
	s.offset = Vector2(-71, -72)
	s.scale = Vector2.ONE * Player.SPR
	s.position = at
	s.rotation = facing + PI / 2
	s.set_meta("home", facing)
	s.show_behind_parent = true
	add_child(s)
	return s


func _ready() -> void:
	_bubbles = Node2D.new()
	_bubbles.name = "Bubbles"
	_bubbles.visibility_layer = GameWorld.LABELS
	_bubbles.z_index = 5
	_bubbles.draw.connect(_draw_bubbles)
	add_child(_bubbles)


func _exit_tree() -> void:
	if not _sitting.is_empty() and Run.P != null and Run.P.is_inside_tree():
		Run.P.get_viewport().get_camera_2d().zoom = Vector2.ONE * GameWorld.ZOOM
	if _me == self: _me = null


# ---------- what is near ----------
## A paper to read, or the fire to sit by.
static func near(_zone: Zone, p: Vector2) -> String:
	if _me == null: return ""
	for q in _me._papers: if _storey(q) == Run.P.storey and p.distance_to(_at(q)) < (54 if _storey(q) == 0 else 44): return "paper:" + q.id
	if Run.P.storey == 0 and _me._open() and not _me._tables.is_empty() and _me._sitting.is_empty() and p.distance_to(_at(RumourData.FIRE.at)) < 60: return "fire"
	return ""


## Where something is: in squares of the zone, or, with a house, in squares of that house, on the floor it says.
static func _at(q) -> Vector2:
	if q is Array: return Vector2(q[0], q[1]) * RumourData.T
	return Settle.spot(q.get("zone", Run.zone.id if Run.zone != null else Save.d.zone), q.house, q.at[0], q.at[1]) if q.has("house") else _at(q.at)
static func _storey(q) -> int: return int(q.get("storey", 0)) if q is Dictionary else 0


## People are about: not on the lamps' one night, nor where they are afraid of you.
func _open() -> bool: return not Lamps.night() and not Karma.stage(Save.d.zone)[1] in ["guards", "alarm"]


## A paper is taken: it goes into your book.
static func taken(id: String) -> void:
	if _me != null: _me._papers = _me._papers.filter(func(q): return q.id != id)


# ---------- the talk ----------
func _process(dt: float) -> void:
	if is_queued_for_deletion() or get_parent().is_queued_for_deletion(): return
	queue_redraw()
	_bubbles.queue_redraw()
	if Run.mode != "play" or Run.P == null: return
	var there := _open()
	var late := Daytime.night()      # (nobody stands talking in the street; the inn is another matter)
	for q in _pairs:
		for s in q.who:
			s.visible = there and not late
			if q.storey > 0:
				s.z_as_relative = false
				s.z_index = Storeys.z_at(q.storey, s.position, 2)
				s.visible = there and not late and Storeys.seen(q.storey, s.position)
	for s in _tables: s.visible = there and (not Storeys.on() or Storeys.seen(0, s.position))
	if not there:
		_talk = {}
		if not _sitting.is_empty(): _rise()
		return
	var P := Run.P.position
	for q in _pairs: q.rest = maxf(0, q.rest - dt)
	if not _sitting.is_empty(): _sit(dt)
	elif Hush.silent() or Homes.still(): _talk = {}
	elif _talk.is_empty(): _begin(P)
	if not _talk.is_empty(): _go_on(dt, P)
	for q in _pairs: for s in q.who: _face(s, P, dt)
	for s in _tables: _face(s, P, dt)


## Each looks at the other, or at you when it is you they are talking to.
func _face(s: Sprite2D, P: Vector2, dt: float) -> void:
	var to: float = s.get_meta("home")
	if not _talk.is_empty() and _talk.get("you", false) and s in [_talk.a, _talk.b]: to = (P - s.position).angle()
	s.rotation = lerp_angle(s.rotation, to + PI / 2, minf(1, dt * 7))


## The pair you have come up to starts talking.
func _begin(P: Vector2) -> void:
	if Run.fight > 0 or Lamps.fighting() or Daytime.night(): return
	var near := _pairs.filter(func(q): return q.rest <= 0 and q.storey == Run.P.storey and q.at.distance_to(P) < RumourData.START)
	near.sort_custom(func(a, b): return a.at.distance_to(P) < b.at.distance_to(P))
	for q in near:
		_talk = {"a": q.who[0], "b": q.who[1], "i": 0, "t": 0.0, "pair": q, "at": q.at}
		var z: String = Save.d.zone
		if Karma.hostile(z) or Karma.wary(z):
			_talk.merge({"lines": [RumourData.HUSH[floori(Run.rand() * 2) % 2]], "key": -1, "id": "", "you": true})
			return
		_talk.merge(_words(z, Save.d.played - float(Save.d.get("news_at", -1e9)) > RumourData.NEWS_REST))
		return


## What two people say in this place: news if there is any, or what you have changed, or nothing in particular.
func _words(place: String, news: bool) -> Dictionary:
	var r := Rumours.to_tell(place) if news else {}
	if not r.is_empty():
		var s := Rumours.said_in(r, place)
		if place != "inn" and Karma.stage(place)[1] in ["greeted", "remembered", "famous"]:
			return {"lines": [RumourData.TELL, s.lines[s.key]], "key": 1, "id": r.id, "you": true}
		return {"lines": s.lines, "key": s.key, "id": r.id}
	var rung := Homes.gossip()
	if not rung.is_empty(): return {"lines": rung, "key": -1, "id": ""}
	var some: Array = RumourData.AFTER.get(place, []).filter(func(x): return Rumours.holds(x[0])).map(func(x): return x[1]) + RumourData.SMALL.get(place, [])
	if some.size() > 1: some = some.filter(func(x): return x[0] != _last)
	var x: Array = some[floori(Run.rand() * some.size()) % some.size()]
	_last = x[0]
	return {"lines": x, "key": -1, "id": ""}


static func _secs(line: String) -> float: return clampf(1.0 + line.length() / 24.0, 1.9, 5.2)


func _go_on(dt: float, P: Vector2) -> void:
	var inn: bool = _talk.has("inn")
	if not inn and P.distance_to(_talk.at) > RumourData.LOSE:
		_talk.pair.rest = 4.0
		_talk = {}
		return
	_talk.t += dt
	# (you are walking on past them: they get to the point, so that nobody has to stand still to be told things)
	var far := P.distance_to(_talk.at)
	_talk.near = minf(_talk.get("near", far), far)
	if _talk.i < _talk.key and _talk.t > 1.5 and far > _talk.near + 40 and far > 110:
		_talk.i = _talk.key
		_talk.t = 0.0
	# the news is yours once its line has been said for a moment, and you were there to hear it
	if _talk.i == _talk.key and _talk.id != "" and _talk.t > .9 and (inn or P.distance_to(_talk.at) < RumourData.HEAR):
		var id: String = _talk.id
		_talk.id = ""
		Save.d.news_at = Save.d.played
		if inn: Save.d.inn_at = Save.d.played
		Rumours.learn(id, "talk:" + ("inn" if inn else Save.d.zone))
	if _talk.t < _secs(tr(_talk.lines[_talk.i])): return
	_talk.t = 0.0
	_talk.i += 1
	if _talk.i < _talk.lines.size(): return
	if _talk.has("pair"): _talk.pair.rest = 5.0 if _talk.id != "" else RumourData.TALK_REST
	_talk = {}


# ---------- the fire of the Lit Lamp ----------
static func sitting() -> bool: return _me != null and not _me._sitting.is_empty()


## They have already told you all they had for now: the fire is only good to wait by.
static func told() -> bool: return Save.d.played - float(Save.d.get("inn_at", -1e9)) <= RumourData.INN_REST

static func sit() -> void:
	if _me == null or sitting(): return
	var P := Run.P
	P.position = _at(RumourData.FIRE.at)
	P.kx = 0
	P.ky = 0
	var z: String = Save.d.zone
	_me._sitting = {"t": 0.0, "n": 0, "wait": 1.2, "news": Save.d.played - float(Save.d.get("inn_at", -1e9)) > RumourData.INN_REST, "hush": Karma.hostile(z) or Karma.wary(z)}
	_me._look(_at(RumourData.FIRE.see) - P.position, 1.02)


## The tables talk one after another: the news first, then this and that, and they go back to their soup.
func _sit(dt: float) -> void:
	_sitting.t += dt
	if Run.P.move.length() > .3 or Run.fight > 0:
		_rise()
		return
	if not _talk.is_empty(): return
	_sitting.wait -= dt
	if _sitting.wait > 0 or _sitting.n > 2: return
	if _sitting.hush:
		_sitting.n = 3
		Run.toast(tr(RumourData.QUIET), Color("#cfc9ef"))
		return
	if _sitting.n == 2:
		_sitting.n = 3
		Run.toast(tr(RumourData.SOUP), Color("#cfc9ef"))
		return
	var p: Array = RumourData.PAIRS[_sitting.n % 2]
	_talk = {"a": _tables[p[0]], "b": _tables[p[1]], "i": 0, "t": 0.0, "inn": true, "at": _at(RumourData.FIRE.at)}
	_talk.merge(_words("inn", _sitting.news))
	_sitting.news = false
	_sitting.n += 1
	_sitting.wait = 1.4


func _rise() -> void:
	_sitting = {}
	if _talk.has("inn"): _talk = {}
	_look(Vector2.ZERO, GameWorld.ZOOM)


static func look_away() -> Vector2: return _me._lean if _me != null else Vector2.ZERO


## The view leans toward the tables while you listen, and comes back.
func _look(to: Vector2, zoom: float) -> void:
	var cam: Camera2D = Run.P.get_viewport().get_camera_2d() if Run.P != null and Run.P.is_inside_tree() else null
	if cam == null: return
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "_lean", to, .7)
	tw.tween_property(cam, "zoom", Vector2.ONE * zoom, .7)


# ---------- drawing ----------
func _draw() -> void:
	for q in _papers:
		var at := _at(q)
		if Storeys.on() and not Storeys.shows(_storey(q), at): continue
		_paper(self, at, q.get("turn", 0.0) + (Settle.lean(q.zone, q.house) if q.has("house") else 0.0), q.kind, Run.P != null and Run.P.position.distance_to(at) < 220)


## A paper seen from above (a stand-in until the Cartographer draws them): its shadow, the sheet with a corner folded, its
## lines of ink, and a small glint now and then as you come near.
static func _paper(ci: CanvasItem, at: Vector2, turn: float, kind: String, close: bool) -> void:
	var up := kind == "notice"
	var w := 13.0 if up else 12.0
	var h := 16.0 if up else 15.0
	ci.draw_set_transform(at + Vector2(2, 3), turn)
	ci.draw_rect(Rect2(-w, -h, w * 2, h * 2), Color(0, 0, 0, .35))
	ci.draw_set_transform(at, turn)
	var sheet := PackedVector2Array([Vector2(-w, -h), Vector2(w - 7, -h), Vector2(w, -h + 7), Vector2(w - .6, h - 1), Vector2(-w + .8, h)])
	ci.draw_colored_polygon(sheet, Color("#efe4c6"))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(w - 7, -h), Vector2(w - 7, -h + 7), Vector2(w, -h + 7)]), Color("#cbb98d"))
	sheet.append(sheet[0])
	ci.draw_polyline(sheet, Color("#4a3a26"), 1.6, true)
	var y: float = -h + (9.0 if up else 7.0)
	if up:
		ci.draw_line(Vector2(-w + 5, y), Vector2(w - 5, y), Color("#5a2a1a"), 3.2, true)
		y += 6.5
	while y < h - 4:
		ci.draw_line(Vector2(-w + 4, y), Vector2(w - (4 if int(y) % 3 else 10), y), Color("#6a563a", .8), 1.3, true)
		y += 4.4
	if up: ci.draw_circle(Vector2(0, -h + 3.4), 2.2, Color("#3a3a42"), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	var k := fmod(Run.time + at.x * .01, 2.6)
	if close and k < .5:
		var a := sin(k / .5 * PI)
		var g := at + Vector2(w * .5, -h * .5).rotated(turn)
		for d in [Vector2(6, 0), Vector2(0, 6)]: ci.draw_line(g - d * a, g + d * a, Color(1, .96, .8, a * .9), 1.6, true)


func _draw_bubbles() -> void:
	if Run.quiet or is_queued_for_deletion(): return
	if not _talk.is_empty() and _talk.i < _talk.lines.size():
		var text := tr(_talk.lines[_talk.i])
		# (who says it: they take turns, and the news to you is told by the second)
		var s: Sprite2D = _talk.a if _talk.i % 2 == 0 else _talk.b
		var total := _secs(text)
		TroubleLayer.bubble_on(_bubbles, s.position + Vector2(0, -34), text, clampf(minf(_talk.t * 6, (total - _talk.t) * 5), 0, 1))
	var key := {"key": Controls.prompt("interact")}
	for q in _papers:
		if Run.talk_to == "paper:" + q.id: Look.wtext(_bubbles, Look.BODY, 13, tr(RumourData.READ).format(key), _at(q) + Vector2(0, -30), Color("#ffd76a"))
	if Run.talk_to == "fire": Look.wtext(_bubbles, Look.BODY, 13, tr(DaytimeData.WAIT if told() else RumourData.SIT).format(key), _at(RumourData.FIRE.at) + Vector2(0, 46), Color("#ffd76a"))
	elif not _sitting.is_empty() and _sitting.t < 6: Look.wtext(_bubbles, Look.BODY, 13, tr(RumourData.UP), Run.P.position + Vector2(0, 46), Color("#cfc9ef", clampf(6 - _sitting.t, 0, 1)))

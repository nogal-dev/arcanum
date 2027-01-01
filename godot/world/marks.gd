class_name ZoneMarks
extends Node2D
## What stands on a zone's ground above its picture (drawWorld in render.ts, after the ground): the exits with
## where they lead (greyed while sealed), the signs over buildings, and the villagers, who turn to face you when you
## come near, with their name, their role, "press to talk", and a gold "!" when a reward waits with them.
## Since v0.63.1 they carry themselves by what the place thinks of you (Karma.stage): they greet you and come closer,
## watch you from afar, turn their backs and step away; at the alarm the bell rings and they run indoors; infamous where
## there are no guards, they flee and leave a bundle behind; with a house of their own there (v0.76.1), they run home, lock
## the door and leave the bundle on the step. Where each one is lives in Run.people.

const FAR := 1700.0          # nobody's name is written farther than this from you

var zone: Zone
var _people := {}
var _roofs: Settle.Roofs = null  # (found once: names under a closed roof aren't drawn)
var _stage := ""
var _stage_t := 0.0
var _rang := -1.0
var _here := 0.0  # seconds in this zone  # when the bell rang (rings spread from the Hall for a few seconds)
var _bundles := []  # [{id, at}]


## Where a villager stands now.
static func where(n: Dictionary) -> Vector2:
	var p = Run.people.get(n.id)
	return p.at if p != null else Vector2(n.x, n.y)


## Gone indoors or fled: nobody to talk to.
static func gone(id: String) -> bool: return Run.people.get(id, {}).get("gone", false) or Run.people.get(id, {}).get("abed", false) or away(id)
## Not here at all just now: in bed, or at another trade.
static func away(id: String) -> bool: return Adventurers.absent(id, Run.zone) or Thaw.absent(id, Run.zone) or Missing.absent(id, Run.zone) or Lamps.absent(id) or Commission.absent(id, Run.zone) or Hush.absent(id, Run.zone) or Quarry.absent(id, Run.zone) or Smoke.absent(id, Run.zone) or Favour.absent(id, Run.zone) or Spill.absent(id, Run.zone) or Sinking.absent(id, Run.zone) or ReedNight.absent(id, Run.zone) or Witch.absent(id, Run.zone) or Beacon.absent(id, Run.zone) or Knell.absent(id, Run.zone) or Surge.absent(id, Run.zone) or Kite.absent(id, Run.zone) or Storm.absent(id, Run.zone) or Skies.absent(id, Run.zone)


var _labels: Node2D


func _ready() -> void:
	_labels = Node2D.new()
	_labels.name = "Labels"
	_labels.visibility_layer = GameWorld.LABELS
	_labels.draw.connect(_draw_labels)
	add_child(_labels)
	Run.people = {}
	Run.escort = {}
	Kite.new_day()
	for n in zone.def.get("npcs", []): Run.people[n.id] = {"at": Vector2(n.x, n.y), "to": Vector2(n.x, n.y), "gone": false, "bark": -1e9, "near": false, "fled": false, "a": 1.0}
	z_index = 2  # with the creatures, under the air layer and you
	for n in zone.def.get("npcs", []):
		var s := Sprite2D.new()
		var path := "res://assets/people/%s.png" % n.get("sprite", n.id)
		if ResourceLoader.exists(path):
			s.texture = load(path)
			s.centered = false
			s.offset = Vector2(-71, -72)
			s.scale = Vector2.ONE * Player.SPR
			s.position = Vector2(n.x, n.y)
			# with the creatures (z 2), over the troubles' scenes (z 1, which hid Pell below his farmhouse), and drawn
			# before this node, so under the names drawn here
			s.show_behind_parent = true
			add_child(s)
			_people[n.id] = s


func _process(dt: float) -> void:
	# a zone just left (you died, or walked out) is freed at the end of the frame; its people are no longer in Run
	if is_queued_for_deletion() or get_parent().is_queued_for_deletion(): return
	var P := Run.P
	_stage_t -= dt
	if _stage_t <= 0:
		_stage_t = .5
		_stage = Karma.stage(zone.def.id)[1] if not zone.def.get("npcs", []).is_empty() else "unknown"
	var guarded: bool = zone.def.get("npcs", []).any(func(n): return n.id == KarmaData.GUARD)
	var alarm := _stage == "alarm" and guarded
	var fear := _stage in ["guards", "alarm"] and not guarded
	# (whoever has another place today is already there when you arrive)
	if _here == 0: for n in zone.def.get("npcs", []):
		if Kite.home(n.id) != null: Run.people[n.id].at = Kite.home(n.id)
		if Nest.home(n.id) != null: Run.people[n.id].at = Nest.home(n.id)
		if Storm.home(n.id) != null: Run.people[n.id].at = Storm.home(n.id)
		if Skies.home(n.id) != null: Run.people[n.id].at = Skies.home(n.id)
		if Drop.home(n.id) != null: Run.people[n.id].at = Drop.home(n.id)
		if Thaw.home(n.id) != null: Run.people[n.id].at = Thaw.home(n.id)
		if Missing.home(n.id) != null: Run.people[n.id].at = Missing.home(n.id)
		if Props.home(n.id) != null: Run.people[n.id].at = Props.home(n.id)
	_here += dt
	# the bell rings a moment after you arrive, once the zone's name has gone
	if alarm and _rang < 0 and P != null and _here > KarmaData.BELL_AFTER:
		_rang = Run.time
		Run.txt(P.position.x, P.position.y + 110, tr(KarmaData.ALARM), "#ff8070", true, 3.5)
	alarm = alarm and _rang >= 0
	for n in zone.def.get("npcs", []):
		var me: Dictionary = Run.people[n.id]
		if me.gone: continue
		# in bed, the night the capital's lamps die; those who are up may stand elsewhere (v0.96)
		if away(n.id):
			if _people.has(n.id): _people[n.id].visible = false
			continue
		if Quarry.mate(n.id) != null or Sinking.mate(n.id) != null or Sinking.behind(n.id) or Flow.mate(n.id) != null or Favour.mate(n.id) != null or Spill.mate(n.id) != null or Porter.mate(n.id) != null:      # (they are bodies of their own, world/mates.gd: only their names are drawn here)
			if _people.has(n.id): _people[n.id].visible = false
			continue
		var moved = Lamps.home(n.id)
		if moved == null: moved = Commission.home(n.id)
		if moved == null: moved = Beacon.home(n.id)
		if moved == null: moved = ReedNight.home(n.id)
		if moved == null: moved = Witch.home(n.id)
		if moved == null: moved = Flow.home(n.id)
		if moved == null: moved = Herd.home(n.id)
		if moved == null: moved = Porter.home(n.id)
		if moved == null: moved = Spill.home(n.id)
		if moved == null: moved = Favour.home(n.id)
		if moved == null: moved = Storm.home(n.id)
		if moved == null: moved = Skies.home(n.id)
		if moved == null: moved = FogScene.home(n.id)
		if moved == null: moved = Kite.home(n.id)
		if moved == null: moved = Nest.home(n.id)
		if moved == null: moved = Props.home(n.id)
		if moved == null: moved = Missing.home(n.id)
		if moved == null: moved = Thaw.home(n.id)
		if moved == null: moved = Adventurers.home(n.id)
		if moved == null: moved = Drop.home(n.id)
		var home: Vector2 = moved if moved != null else Vector2(n.x, n.y)
		# at night they are in bed (v0.172)
		if Bedtime.due(n.id) and not alarm and not (fear and me.fled) and not Bedtime.hosts(n.id):
			if not me.has("abed") and (_here <= dt * 2 or Daytime.rushing() or Bedtime.nightly(n.id) or Bedtime.unseen(me.at)): _to_bed(n, me)
			if me.has("abed"): continue
			var bed := Bedtime.door(n.id, me.at)
			if bed != Vector2.INF:
				me.at = me.at.move_toward(bed, DaytimeData.WALK * dt)
				if _people.has(n.id):
					_people[n.id].position = me.at
					_people[n.id].rotation = (bed - me.at).angle() + PI / 2 if me.at.distance_to(bed) > 1 else _people[n.id].rotation
				if me.at.distance_to(bed) < 6: _to_bed(n, me)
				continue
		elif me.has("abed"):
			var out := Bedtime.door(n.id, home)
			if Bedtime.nightly(n.id) and not Bedtime.unseen(home) and _here > 1 and not Daytime.rushing(): continue      # (nobody sees that one arrive)
			me.erase("abed")
			me.at = home if out == Vector2.INF or _here <= dt * 2 or Daytime.rushing() or Bedtime.nightly(n.id) or Bedtime.unseen(home) else out
			Bedtime.lock(n.id, false)
		var d: float = P.position.distance_to(me.at) if P != null else 1e9
		var toward: Vector2 = (P.position - me.at).normalized() if P != null and d > 1 else Vector2.DOWN
		var look := PI / 2
		var speed := 210.0 if Lamps.hurry(n.id) or Kite.hurry(n.id) or Nest.hurry(n.id) or Flow.hurry(n.id) or Herd.hurry(n.id) or Drop.hurry(n.id) or Thaw.hurry(n.id) or Missing.hurry(n.id) or Props.hurry(n.id) or Commission.home(n.id) != null else KarmaData.SLIDE
		var tier := _tier()
		me.to = home
		if n.id == KarmaData.GUARD and guarded and _stage in ["guards", "alarm"] and P != null and _here > KarmaData.BELL_AFTER:
			# the guard comes for you: a warning, then he walks you out
			speed = KarmaData.RUN * .6
			look = toward.angle()
			if not Run.escort.is_empty(): me.to = P.position + toward.orthogonal() * 50
			elif d > 90: me.to = P.position - toward * 80
			else: me.to = me.at
			if d < 110 and not me.has("warned"):
				me.warned = Run.time
				_bark(n, me, [KarmaData.GUARD_WARN], true)
			if me.has("warned") and Run.escort.is_empty() and (Run.time - me.warned > KarmaData.GUARD_GRACE or Run.last_cast > me.warned):
				_walk_out(n, me)
		elif alarm and n.id != KarmaData.GUARD:
			# to their own door, and in
			var h: Array = KarmaData.HOMES.get(n.id, [n.x, n.y])
			me.to = Vector2(h[0], h[1])
			speed = KarmaData.RUN
			look = (me.to - me.at).angle()
			if not me.fled:
				me.fled = true
				_bark(n, me, KarmaData.ALARM_RUN, true)
			if me.at.distance_to(me.to) < 8: me.gone = true
		elif fear and not n.get("guard", false):  # (the capital's guards hold their posts)
			if not me.fled and d < KarmaData.FLEE:
				me.fled = true
				# to their own house if they have one here (and you are not in it), or off across the fields
				var door := Settle.home_of(n.id)
				if door != null and not door.indoors(P.position):
					var way := _way(me.at, door.step())
					if not way.is_empty():
						me.door = door
						me.way = way + door.hide_at
				if me.has("door"): _bark(n, me, KarmaData.ALARM_RUN, true)
				else: _leave(n, me, home)
			if me.has("door") and me.door.indoors(P.position):
				me.erase("door")  # you got in first: anywhere but there
				_leave(n, me, me.at)
			if me.has("door"):
				speed = KarmaData.RUN
				me.to = me.way[0]
				look = (me.to - me.at).angle() if me.at.distance_to(me.to) > 1 else look
				if me.way.size() <= me.door.hide_at.size(): me.door.turn(true)
				if me.at.distance_to(me.to) < 4:
					me.way.pop_front()
					if me.way.is_empty():
						# in: the door locked behind them, the bundle left on the step
						me.door.turn(false)
						me.door.locked = true
						me.gone = true
						me.inside = true
						_leave(n, me, me.door.step())
			elif me.fled:
				me.to = me.at - toward * 600
				speed = KarmaData.RUN
				look = -toward.angle()
				me.a = maxf(0, me.a - dt * 1.2)
				if me.a <= 0: me.gone = true
		elif tier == "hated":
			if d < KarmaData.NEAR:
				me.to = home - toward * KarmaData.STEP * 2
				look = toward.angle() + PI  # their back to you
		elif tier == "wary":
			var far := KarmaData.WATCH if _stage in ["watched", "feared"] else KarmaData.NEAR * 1.5
			if d < far: look = toward.angle()
			if _stage == "feared" and d < 150: me.to = home - toward * KarmaData.STEP
		elif d < KarmaData.NEAR or (_stage == "famous" and d < 400):
			look = toward.angle()
			if _stage == "remembered": me.to = home + toward * KarmaData.STEP
			elif _stage == "famous": me.to = home + toward * KarmaData.STEP * 2
		var busy = Commission.facing(n.id)
		if busy != null and Commission.busy(n.id): look = busy
		# a word as you come near
		var near: bool = d < KarmaData.NEAR
		var late := Bedtime.says(n.id) if near and not me.near and not alarm and not fear and Run.mode == "play" else ""
		if late != "": _bark(n, me, [late], true)
		elif near and not me.near and tier != "" and not alarm and not fear:
			var news := Homes.barks()          # (the bell has been rung, and it wasn't nothing)
			_bark(n, me, news if not news.is_empty() else KarmaData.BARKS["famous" if _stage == "famous" else tier], false)
		me.near = near
		me.at = me.at.move_toward(me.to, speed * dt)
		if _people.has(n.id):
			_people[n.id].position = me.at
			_people[n.id].rotation = look + PI / 2
			_people[n.id].modulate.a = me.a
			_people[n.id].visible = not me.gone or me.has("inside")
			if Storeys.on():
				# on the floors of a house: under the one over them, or on their own
				var st := int(n.get("storey", 0))
				_people[n.id].z_as_relative = false
				_people[n.id].z_index = Storeys.z_at(st, me.at, 2)
				if st > 0 and not Storeys.seen(st, me.at): _people[n.id].visible = false
	# a bundle left behind: walk over it to take it
	for b in _bundles.duplicate():
		if P != null and P.position.distance_to(b.at) < 40:
			_bundles.erase(b)
			var gifts: Dictionary = Save.d.get("gifts", {})
			gifts[b.id] = Save.d.played
			Save.d.gifts = gifts
			Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + KarmaData.GIFT_REST)
			Run.toast(tr(KarmaData.BUNDLE_TOAST).format({"name": tr(b.name), "m": roundi(Save.d.rested / 60)}), Color("#c9a0a0"))
	queue_redraw()


func _to_bed(n: Dictionary, me: Dictionary) -> void:
	me.abed = true
	Bedtime.lock(n.id, true)
	if _people.has(n.id): _people[n.id].visible = false


## Something left so that you go (once a day from each person), with a word.
func _leave(n: Dictionary, me: Dictionary, at: Vector2) -> void:
	_bark(n, me, [KarmaData.FLEE_LINE], true)
	if Save.d.played - float(Save.d.get("gifts", {}).get(n.id, -1e9)) > KarmaData.DAY: _bundles.append({"id": n.id, "name": n.name, "at": at})


## The guard takes you to the nearest way out; the place won't have you back until tomorrow.
func _walk_out(n: Dictionary, me: Dictionary) -> void:
	var P := Run.P
	var best = null
	for ex in zone.def.exits:
		if not Guild.exit_open(ex): continue
		var c := Vector2(ex.x + ex.w / 2.0, ex.y + ex.h / 2.0)
		if best == null or P.position.distance_to(c) < P.position.distance_to(best[0]): best = [c, ex]
	if best == null: return
	var way := _way(P.position, best[0])
	Run.escort = {"to": way[0] if not way.is_empty() else best[0], "way": way, "end": best[0], "zone": best[1].to, "at": Vector2(best[1].tx, best[1].ty)}
	var barred: Dictionary = Save.d.get("barred", {})
	barred[zone.def.id] = Save.d.played + KarmaData.DAY
	Save.d.barred = barred
	_bark(n, me, [KarmaData.GUARD_ESCORT], true)
	Run.toast(tr(KarmaData.ESCORT_TOAST).format({"name": tr(n.name), "place": tr(zone.def.name)}), Color("#c97060"))
	Save.save()


## The way through the streets from a to b: cells of WAY px where you can stand (asked of the physics), the shortest
## walk between them, then only the turns. Empty when there is none (he then walks you straight).
func _way(a: Vector2, b: Vector2) -> Array:
	const WAY := 48.0
	var space := get_world_2d().direct_space_state
	var q := PhysicsShapeQueryParameters2D.new()
	var c := CircleShape2D.new()
	c.radius = 18
	q.shape = c
	q.collision_mask = Zone.L_WALK
	var cols := ceili(zone.size.x / WAY)
	var rows := ceili(zone.size.y / WAY)
	var free := func(x: int, y: int) -> bool:
		if x < 0 or y < 0 or x >= cols or y >= rows: return false
		q.transform = Transform2D(0, Vector2((x + .5) * WAY, (y + .5) * WAY))
		return space.intersect_shape(q, 1).is_empty()
	var start := Vector2i(floori(a.x / WAY), floori(a.y / WAY))
	var goal := Vector2i(clampi(floori(b.x / WAY), 0, cols - 1), clampi(floori(b.y / WAY), 0, rows - 1))
	var from := {start: start}
	var open := [start]
	var seen := {}
	while not open.is_empty():
		var at: Vector2i = open.pop_front()
		if at == goal: break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: Vector2i = at + d
			if from.has(nx): continue
			var ok: bool = seen[nx] if seen.has(nx) else free.call(nx.x, nx.y)
			seen[nx] = ok
			if not ok and nx != goal: continue
			from[nx] = at
			open.append(nx)
	if not from.has(goal): return []
	var cells := [goal]
	while cells[0] != start: cells.push_front(from[cells[0]])
	var out := []
	for i in range(1, cells.size()):
		# keep only the turns, and the end
		if i == cells.size() - 1 or cells[i] - cells[i - 1] != cells[i + 1] - cells[i]:
			out.append((Vector2(cells[i]) + Vector2(.5, .5)) * WAY)
	out.append(b)
	return out


## liked, wary or hated; "" while unknown.
func _tier() -> String:
	if _stage in ["greeted", "remembered", "famous"]: return "liked"
	if _stage in KarmaData.WARY: return "wary"
	if _stage in KarmaData.HOSTILE: return "hated"
	return ""


func _bark(n: Dictionary, me: Dictionary, lines: Array, now: bool) -> void:
	if Hush.silent() or Homes.still() or (not now and Run.time - me.bark < KarmaData.BARK_GAP): return
	me.bark = Run.time
	me.say = tr(lines[floori(Run.rand() * lines.size()) % lines.size()])
	me.say_t = KarmaData.BARK_SECS


func _draw() -> void:
	# (over the dark of the capital's night, v0.96)
	_labels.z_index = 5 if Lamps.night(zone) or Sight.night else 8 if Daytime.dark_out() and Daytime.open_air(zone) or FogScene.hides() else 0
	_labels.queue_redraw()


## Signs, exits, names, bubbles and marks, on their own node so the book's pictures leave them out (LABELS).
func _draw_labels() -> void:
	var L := _labels
	if Run.quiet or is_queued_for_deletion() or get_parent().is_queued_for_deletion(): return
	var f := Look.BODY
	for s in zone.def.get("signs", []):
		# A small plaque over the building.
		var t := tr(s[2])
		var w := Look.TITLE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x / 2 + 10
		var r := Rect2(s[0] - w, s[1] - 12, w * 2, 24)
		Look.rrect(L, r, 4, Color("#0d0b1cd0"))
		Look.rrect_line(L, r, 4, Look.BRASS, 1.2)
		Ink.draw(L, Look.TITLE, 13, t, Vector2(s[0], s[1]), Color("#f1e6c8"))
	for ex in zone.def.exits:
		if not Guild.exit_open(ex): continue
		var closed := Workshops.shut(ex)
		var shut: bool = closed or (ex.get("sealed", false) and not Run.E.is_empty())
		var r := Rect2(ex.x, ex.y, ex.w, ex.h)
		if not (ex.get("ask", false) or ex.get("gate", false)):
			var lies := Rect2(-r.size / 2, r.size)
			L.draw_set_transform_matrix(Portals.frame(ex))
			L.draw_rect(lies, Color("#55505033") if shut else Color("#b9a8ff22"))
			L.draw_rect(lies, Color("#6a6460") if shut else Color("#b9a8ff"), false, 2)
			L.draw_set_transform(Vector2.ZERO)
		var label := tr(ex.label)
		# the gate of a big building: its name on a plaque over it, and the button that takes you in
		if ex.get("ask", false):
			var c := r.get_center()
			var hw := Look.TITLE.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x / 2 + 10
			var up := 134.0 if ex.get("side", "") == "e" else 62.0      # (over the pillar, when the gate looks aside)
			var pl := Rect2(c.x - hw, c.y - up, hw * 2, 24)
			Look.rrect(L, pl, 4, Color("#0d0b1cd0"))
			Look.rrect_line(L, pl, 4, Look.BRASS, 1.2)
			Ink.draw(L, Look.TITLE, 13, label, pl.get_center(), Color("#f1e6c8"))
			if Bedtime.hall_shut(ex.to): Look.wtext(L, f, 13, tr(DaytimeData.SHUT), c + Vector2(0, -up - 12), Color("#9a948c"))
			if Run.talk_to == "enter:%d" % zone.def.exits.find(ex):
				Look.wtext(L, f, 13, tr(HallData.ENTER).format({"key": Controls.prompt("interact"), "place": label}), c + Vector2(0, -up - 12), Color("#ffd76a"))
			continue
		# a door or a stair inside the zone: its name over it
		if ex.get("inner", false):
			var dir := Vector2(ex.dir[0], ex.dir[1])
			var c := r.get_center() - dir * (maxf(ex.w, ex.h) / 2.0 + 22)
			var arrow: String = {Vector2.UP: "↑ ", Vector2.DOWN: "↓ ", Vector2.LEFT: "← ", Vector2.RIGHT: "→ "}.get(dir, "")
			Look.wtext(L, f, 14, arrow + label, c + Vector2(0, 5), Color("#e8e2ff"))
			continue
		if ex.w > ex.h:
			var top: bool = ex.y < zone.size.y / 2
			var t := tr("{label} · closed" if closed else "{label} · sealed").format({"label": label}) if shut else label
			t = ("↑ " if top else "↓ ") + t
			if ex.has("turn"):                                    # (across a street at an angle: its name on your side of it)
				Look.wtext(L, f, 14, t, Portals.middle(ex) - Portals.outward(ex, zone.size) * 62, Color("#9a948c") if shut else Color("#e8e2ff"))
				continue
			Look.wtext(L, f, 14, t, Vector2(ex.x + ex.w / 2, ex.y + ex.h + 78 if ex.y < 50 else ex.y - 8), Color("#9a948c") if shut else Color("#e8e2ff"))
			continue
		var w := f.get_string_size(label + " →", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		if ex.x < 50: Look.wtext(L, f, 14, "← " + label, Vector2(ex.x + ex.w + 8 + w / 2, ex.y + ex.h / 2 + 4), Color("#e8e2ff"))
		else: Look.wtext(L, f, 14, label + " →", Vector2(ex.x - 8 - w / 2, ex.y + ex.h / 2 + 4), Color("#e8e2ff"))
	if (Run.talk_to.begins_with("wait:") or Run.talk_to.begins_with("rest:")) and Run.P != null: Look.wtext(L, f, 14, Daytime.prompt(Run.talk_to), Run.P.position + Vector2(0, 46), Color("#ffd76a"))
	# the bell: rings spreading from the Hall of the Seven
	if _rang >= 0 and Run.time - _rang < 4:
		var b := Vector2(KarmaData.BELL[0], KarmaData.BELL[1])
		for i in 3:
			var k := fmod(Run.time - _rang + i * .5, 1.5) / 1.5
			L.draw_arc(b, 40 + k * 260, 0, TAU, 48, Color(1, .75, .4, (1 - k) * .7), 4, true)
	for b in _bundles:
		L.draw_circle(b.at + Vector2(2, 3), 11, Color(0, 0, 0, .35))
		L.draw_circle(b.at, 11, Color("#8a6a44"))
		L.draw_arc(b.at, 11, 0, TAU, 20, Color("#3a2a1a"), 2, true)
		L.draw_line(b.at + Vector2(-4, -10), b.at + Vector2(4, -14), Color("#3a2a1a"), 2)
		Look.wtext(L, f, 13, tr(KarmaData.BUNDLE), b.at + Vector2(0, 30), Color("#e8d8c0"))
	for n in zone.def.get("npcs", []):
		var me: Dictionary = Run.people[n.id]
		if _roofs == null: _roofs = zone.find_child("Roofs", true, false)
		if (me.gone and not me.has("inside")) or me.has("abed") or away(n.id): continue
		var at: Vector2 = me.at
		if Run.P != null and at.distance_squared_to(Run.P.position) > FAR * FAR: continue      # (well off the screen)
		if Storeys.on() and not Storeys.seen(int(n.get("storey", 0)), at): continue
		if me.get("say_t", 0.0) > 0:
			me.say_t -= get_process_delta_time()
			TroubleLayer.bubble_on(L, at + Vector2(0, -50), me.say, minf(1, me.say_t * 3) * me.a)
		if me.gone: continue  # shut in at home: only their voice
		if not _people.has(n.id) and Mates.by(n.id) == null:
			L.draw_circle(at + Vector2(3, 4), 14, Color(0, 0, 0, .4))
			L.draw_circle(at, 14, Color(n.c))
		if (Commission.facing(n.id) != null or Hush.in_crowd(n.id)) and Run.talk_to != n.id: continue      # (at the pipe: names would cover the glass)
		if _roofs != null and _roofs.hides(at) and Run.talk_to != n.id: continue      # (it would only peep out from under the edge)
		Look.wtext(L, Look.BODY_BOLD, 14, tr(Sinking.called(n)), at + Vector2(0, -30), Color.WHITE)
		if not Sinking.behind(n.id): Look.wtext(L, f, 13, tr(Adventurers.role(n)), at + Vector2(0, 36), Color("#cfc9ef"))
		if Run.talk_to == n.id:
			Look.wtext(L, f, 13, tr("Press {key} to talk").format({"key": Controls.prompt("interact")}), at + Vector2(0, 52), Color("#ffd76a"))
		# A reward waiting with this person: a gold "!" bobbing over their name.
		if not Quests.ready(n.id).is_empty() and me.get("say_t", 0.0) <= 0:      # (not over what they are saying)
			var by := at + Vector2(0, -60 + sin(Run.time * 4) * 3)
			L.draw_circle(by, 11, Color("#1b1638"))
			L.draw_arc(by, 11, 0, TAU, 24, Color("#ffd76a"), 2, true)
			Ink.draw(L, Look.TITLE, 15, "!", by, Color("#ffd76a"))

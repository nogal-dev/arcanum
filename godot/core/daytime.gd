class_name Daytime
## The clock of the world (v0.172, docs/tiempo.md; numbers in DaytimeData): one day every forty minutes of play. It is told by Save.d.played plus
## Save.d.sky, what the sky has been put forward or held back: a quest's night puts it at midnight and holds it there until it is over. Waiting counts as time
## played for everything (word on the roads, whoever you have hired), and Save.d.waited keeps how much of it was waiting, so a slot's card doesn't count it.

static var _rush := {}         # the sky going by: {left, secs}
static var _held := ""         # the zone whose quest is holding the night
static var _spots := {}        # what shines in this zone, found once


static func T(s: String) -> String: return TranslationServer.translate(s)


## (A game begins in the morning, and so does one from before there were days.)
static func _sky() -> float:
	if not Save.d.has("sky"): Save.d.sky = DaytimeData.MORNING - fposmod(float(Save.d.played), DaytimeData.DAY)
	return float(Save.d.sky)


static func _now() -> float: return float(Save.d.played) + _sky()
## Seconds since sunrise.
static func hour() -> float: return fposmod(_now(), DaytimeData.DAY)
## Which day it is.
static func day() -> int: return floori(_now() / DaytimeData.DAY)
static func open_air(zone: Zone = Run.zone) -> bool: return zone != null and zone.def.id in DaytimeData.OPEN


## The night a quest has of its own, where you are.
static func pinned() -> bool:
	return Run.zone != null and (Sight.night or Lamps.night() or OpenDoor.on() and OpenDoor.night() or ReedNight.mode() != "" or Beacon.mode() == "eve" or Surge.mode() != "" or Spill.mode() != "" \
		or Storm.mode() in ["night", "run", "light"])


## It is dark outside, here (and no quest has a night of its own on).
static func night() -> bool: return open_air() and hour() >= DaytimeData.NIGHT and not pinned()
static func dark_out() -> bool: return hour() >= DaytimeData.NIGHT


static func _along(list: Array, at: float) -> Array:
	for i in range(1, list.size()):
		if at <= list[i][0]: return [list[i - 1][1], list[i][1], inverse_lerp(list[i - 1][0], list[i][0], at)]
	return [list[-1][1], list[-1][1], 0.0]


## What the sky does to every colour here. (Those quests that paint their own dark are left to it.)
static func tint(zone: Zone = Run.zone) -> Color:
	if not open_air(zone) or pinned(): return Color.WHITE
	return sky()
static func sky() -> Color:
	var q := _along(DaytimeData.SKY, hour())
	return Color(q[0]).lerp(Color(q[1]), q[2])
## How much lamps and windows shine.
static func glow() -> float:
	var q := _along(DaytimeData.GLOW, hour())
	return lerpf(q[0], q[1], q[2])


# ---------------------------------------------------------------- time goes by

static func enter(zone: Zone) -> void:
	_spots = {}
	_rush = {}
	if zone.def.id != _held: _held = ""
	_quest()
	if night() and zone.def.get("npcs", []).size() > 1 and not Save.d.get("night_hint", false):
		Save.d.night_hint = true
		Run.toast(T(DaytimeData.HINT), Color("#c6cff0"))


static func update(dt: float) -> void:
	_quest()
	if _rush.is_empty(): return
	if Run.fight > 0:
		_rush = {}
		Run.toast(T(DaytimeData.BROKEN), Color("#ff9a7a"))
		return
	var k := minf(dt * _rush.secs / DaytimeData.RUSH, _rush.left)
	_rush.left -= k + dt
	_pass(k)
	if _rush.left <= 0:
		_rush = {}
		Save.save()


## A quest's night has the sky for itself, and when it is over it is morning.
static func _quest() -> void:
	if pinned():
		_held = Run.zone.def.id
		if hour() < DaytimeData.NIGHT: Save.d.sky = _sky() + DaytimeData.MIDNIGHT - hour()
		if hour() > DaytimeData.DAY - 20: Save.d.sky = _sky() - 15
	elif _held != "":
		if _held == Run.zone.def.id: morning()
		_held = ""


## The next morning, without the time in between having been played.
static func morning() -> void:
	if hour() > DaytimeData.MORNING: Save.d.sky = _sky() + DaytimeData.DAY - hour() + DaytimeData.MORNING


static func _pass(secs: float) -> void:
	Save.d.played += secs
	Save.d.waited = float(Save.d.get("waited", 0.0)) + secs
	Hired.waited(secs)


static func rushing() -> bool: return not _rush.is_empty()
## How long until that hour of the day.
static func until(h: float) -> float: return fposmod(h - hour(), DaytimeData.DAY)
static func wait(h: float) -> void:
	var s := until(h)
	if s < 1: s = DaytimeData.DAY
	_rush = {"left": s, "secs": s}


## Asleep: the hour comes at once, behind closed eyes.
static func sleep(h: float) -> void: _pass(until(h))


## Why you can't wait now, or "".
static func bars() -> String:
	if Run.fight > 0: return DaytimeData.IN_FIGHT
	if Hired.alone() or pinned() or Run.zone != null and (Missing.on() and Missing.state() in ["race", "push", "home"]) or Flow.runs() or Herd.mode() != "" or Quarry.marching() or Sinking.out(): return DaytimeData.IN_QUEST
	return ""


## A fire to wait by: yours, a travellers' field's, an inn's.
static func near(p: Vector2) -> String:
	if Run.zone == null or rushing() or Run.P.storey != 0: return ""
	if not Hearth.camp.is_empty() and p.distance_to(Hearth.camp.p) < DaytimeData.NEAR: return "wait:fire"
	var f: Dictionary = Run.zone.map.get("field", {})
	if f.has("fire") and p.distance_to(Vector2(f.fire[0], f.fire[1])) < DaytimeData.NEAR + 20: return "wait:fire"
	if Run.zone.def.id == "hub" and not Karma.stage("hub")[1] in ["guards", "alarm"] and p.distance_to(Vector2(DaytimeData.INN_AT[0], DaytimeData.INN_AT[1])) < DaytimeData.NEAR: return "wait:inn"
	return ""
static func prompt(what: String) -> String: return T(DaytimeData.INN if what == "wait:inn" else DaytimeData.WAIT).format({"key": Controls.prompt("interact")})


# ---------------------------------------------------------------- what shines here at night, each as in Sight.lamps()

static func lights(box: Rect2) -> Array:
	var zone := Run.zone
	if _spots.is_empty(): _find(zone)
	var k := glow()
	var out := []
	for l in _spots.list:
		if not box.grow(l[1]).has_point(l[0]): continue
		if l.size() > 6 and Bedtime.dark_door(l[6]): continue      # (they are asleep)
		out.append([l[0], l[1], l[2] * k, null, l[4], -1.0])
	if zone.def.id == "capgate" or zone.def.id == "workshops":
		for i in _spots.lamps.size():
			if box.grow(260).has_point(_spots.lamps[i]) and (zone.def.id != "capgate" or Lamps.burns(i) != ""): out.append([_spots.lamps[i], DaytimeData.LAMP[0], DaytimeData.LAMP[1] * k, null, Lamps.tint(Lamps.burns(i)) if zone.def.id == "capgate" else DaytimeData.LAMP[2], -1.0])
	# (you are indoors: whoever lives there has a light on)
	var h := Settle.room_at(zone.def.id, Run.P.position)
	if not h.is_empty(): out.append([h[0], maxf(DaytimeData.ROOM[0], h[1]), DaytimeData.ROOM[1] * k, null, DaytimeData.ROOM[2], -1.0])
	if Seek.on(): out += Seek.lights(k)
	if k > .3: out += NightFoes.lights(box)
	if Escort.on(): out.append([Escort.seat(), EscortData.LAMP[1], .9 * k, null, EscortData.LAMP[0], -1.0])
	if Beacon.lit() and zone.def.id == "marsh": out.append([Vector2(BeaconData.TOWER[0], BeaconData.TOWER[1]) * 48, DaytimeData.BEACON[0], DaytimeData.BEACON[1] * k, null, MagicData.ELEMENTS[Beacon.el()].c])
	return out


## The outlaws' fire, by whose light they can see you.
static func campfire() -> Array:
	if _spots.is_empty(): _find(Run.zone)
	return _spots.camp


static func _find(zone: Zone) -> void:
	var D := DaytimeData
	var id: String = zone.def.id
	var out := []
	var put := func(p: Vector2, how: Array, home := "") -> void:
		var l := [p, how[0], how[1], null, how[2], 0.0]
		if home != "": l.append(home)
		out.append(l)
	for q in D.TORCHES.get(id, []): put.call(Vector2(q[0], q[1]), D.TORCH)
	for q in D.WINDOWS.get(id, []): put.call(Vector2(q[0], q[1]), D.WINDOW)
	for d in Settle.doors: if d.storey == 0: put.call(d.step(), D.DOOR, Bedtime.owner(d))
	# the houses that are only drawn: a window on whichever of their sides looks onto something
	if not id in D.DARK_HOUSES:
		var solid: Array = zone.map.get("shut", []) + zone.map.get("turned", []).filter(func(q): return minf(q[2], q[3]) >= 200 and int(q[5]) == 0 if q.size() > 5 else false)
		var boxes := solid.map(func(q): return [Transform2D(deg_to_rad(q[4]), Vector2(q[0], q[1])), Vector2(q[2], q[3]) / 2.0])
		for i in boxes.size():
			if minf(boxes[i][1].x, boxes[i][1].y) < 60 or Tide.deep(zone, boxes[i][0].origin): continue
			for s in 4:
				var side := (s + hash([id, i])) % 4
				var u := Vector2.from_angle(side * PI / 2)
				var along: Vector2 = u.orthogonal() * (float(hash([i, side]) % 100) / 100 - .5) * (boxes[i][1].y if side % 2 == 0 else boxes[i][1].x)
				var p: Vector2 = boxes[i][0] * (u * (boxes[i][1] + Vector2(14, 14)) + along)
				var over: Vector2 = boxes[i][0] * (u * (boxes[i][1] + Vector2(60, 60)) + along)
				if boxes.any(func(b): return Rect2(-b[1], b[1] * 2).has_point(b[0].affine_inverse() * over)): continue
				put.call(p, D.WINDOW)
				break
	if id == "cinder" and not Porter.cold():
		var a: Array = zone.map.ash.lava
		for y in range(120, int(a[3]), 230):
			for x in range(120, int(a[2]), 230):
				var p := Vector2(a[0] + x, a[1] + y)
				if zone.in_lava(p): put.call(p, D.LAVA)
	if id == "rime": put.call(Pulse.heart(), D.HEART)
	var camp = Bandits.camp_at(id)
	var fires := []
	if camp != null and not Bandits.broken(id): fires.append([Bandits.fire(id), D.FIRE[0], D.FIRE[1], null, D.FIRE[2]])
	_spots = {"camp": fires, "list": out, "lamps": zone.map.get("lamps", []).map(func(q): return Vector2(q[0], q[1]))}

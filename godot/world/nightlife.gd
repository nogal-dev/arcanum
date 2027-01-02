class_name Nightlife
## Creatures at night (v0.172; which, in DaytimeData): some sleep where they live, and wake if you come too near, run by or make a noise; others
## come out, away from people and roads' ends, and are gone by morning. They come and go only where you can't see them.

static var w := {}


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {"world": world, "zone": zone, "out": false, "t": 0.0, "spots": []}
	Bedtime.reset()
	if not Daytime.open_air(zone) or not DaytimeData.NIGHT_OUT.has(zone.def.id) or Daytime.pinned(): return
	_places(zone)
	if Daytime.night(): _come(true)


## Where they come out: a way off from some of the day's packs, on firm ground, far from people and from the ways out.
static func _places(zone: Zone) -> void:
	var how: Array = DaytimeData.NIGHT_OUT[zone.def.id]
	var spawns: Array = zone.def.spawns
	var keep := []
	for n in zone.def.get("npcs", []): keep.append(Vector2(n.x, n.y))
	for ex in zone.def.exits: keep.append(Vector2(ex.x + ex.w / 2.0, ex.y + ex.h / 2.0))
	for d in Settle.doors: keep.append(d.step())
	var f: Dictionary = zone.map.get("field", {})
	if f.has("fire"): keep.append(Vector2(f.fire[0], f.fire[1]))
	var camp = Bandits.camp_at(zone.def.id)
	if camp != null: keep.append(camp)
	for i in range(0, spawns.size(), int(how[2])):
		var sp: Dictionary = spawns[i]
		var o := Vector2(sp.x, sp.y)
		for k in 16:
			var p: Vector2 = o + Vector2.from_angle(TAU * (float(k) / 16 + float(absi(hash([zone.def.id, i])) % 100) / 100)) * DaytimeData.AWAY[k % 2]
			if not Rect2(Vector2.ONE * 150, zone.size - Vector2.ONE * 300).has_point(p) or zone.in_lava(p) or keep.any(func(q): return q.distance_to(p) < DaytimeData.CLEAR): continue
			if absf(Heights.level(zone, p) - Heights.level(zone, o)) > .1 or not _free(zone, p): continue
			if zone.def.id == "rime" and p.x > RimeFoeData.SNOW_ENDS * 48: w.spots.append([p, i, RimeFoeData.EAST[0], RimeFoeData.EAST[1]])
			else: w.spots.append([p, i, how[0], _many(how[1], i)])
			break
	for q in NightFoes.lone(zone): w.spots.append([q[0], 0, [q[1]], 1])


## How many of them this time: another number each day, where it isn't always the same.
static func _many(n, i: int) -> int: return int(n) if not n is Array else int(n[0]) + absi(hash([Daytime.day(), i, "many"])) % (int(n[1]) - int(n[0]) + 1)


static func _free(zone: Zone, p: Vector2) -> bool:
	for u in [Vector2.ZERO, Vector2(60, 0), Vector2(-60, 0), Vector2(0, 60), Vector2(0, -60)]:
		if zone.bad_step(p + u, 18) or Heights.has(zone) and (Heights.in_void(zone, p + u) or absf(Heights.level(zone, p + u) - Heights.level(zone, p)) > .1): return false
	return true


## at_once: you have just arrived, or the sky has gone by.
static func _come(at_once: bool) -> void:
	var lv := Rules.zone_levels(w.zone.def.id)
	var many: int = maxi(1, w.zone.def.spawns.size() - 1)
	for s in w.spots:
		if s.size() > 4 or (s[0].distance_to(Run.P.position) < (DaytimeData.CLEAR if at_once else DaytimeData.UNSEEN)): continue
		var pack := []
		for k in int(s[3]):
			var e := Enemy.make(s[2][k % s[2].size()], s[0] + (Vector2.from_angle(TAU * k / s[3]) * 34 if s[3] > 1 else Vector2.ZERO), clampi(lv[0] + floori((lv[1] - lv[0]) * float(s[1]) / many) + 1, lv[0], lv[1]))
			e.set_meta("nightly", true)
			pack.append(w.world.add_creature(e))
		s.append(pack)


static func update(dt: float, _zone: Zone) -> void:
	if w.is_empty() or not Daytime.open_air(w.zone) or not DaytimeData.NIGHT_OUT.has(w.zone.def.id): return
	var night := Daytime.night()
	w.t -= dt
	if w.t <= 0:
		w.t = .3
		if night: _come(Daytime.rushing())
		else: _go()
	for e: Enemy in Run.E:
		if e.def.id in DaytimeData.SLEEPS and e.tier != "boss": _sleep(e, night)


static func _go() -> void:
	for s in w.spots: if s.size() > 4:
		var left := false
		for e in s[4]:
			if not is_instance_valid(e) or e.is_queued_for_deletion() or e.hp <= 0 or not Run.E.has(e): continue
			if e.aggro or not Bedtime.unseen(e.position) and not Daytime.rushing(): left = true
			else:
				Run.E.erase(e)
				e.queue_free()
		if not left: s.resize(4)


static func _sleep(e: Enemy, night: bool) -> void:
	var was: bool = e.asleep
	if not night or e.aggro or e.hp < e.max: e.asleep = false
	elif not was: e.asleep = Vector2(e.hx - e.x, e.hy - e.y).length() < 60
	if not e.asleep: return
	var d := e.position.distance_to(Run.P.position)
	if d < DaytimeData.HEARS or Run.P.running and d < DaytimeData.HEARS_RUN: wake(e)


static func wake(e: Enemy) -> void:
	e.asleep = false
	e.aggro = true
	Run.txt(e.x, e.y - e.r - 14, "!", "#ffd76a", true)


## A spell of yours lands near.
static func noise(p: Vector2, el: String) -> void:
	if not Daytime.night() or not el in SightData.LOUD_ONES: return
	for e in Run.E: if e.asleep and e.position.distance_to(p) < DaytimeData.HEARS_SPELL: wake(e)

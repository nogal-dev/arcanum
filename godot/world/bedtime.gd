class_name Bedtime
## People at night (v0.172; who stays up, in DaytimeData.UP): they go in one after another as the light goes, by the nearest door, and their houses and
## shops are shut until morning. ZoneMarks moves them; here is who, when and where to. A quest that has begun something keeps everybody up.

static var _busy := [-9.0, false]


static func reset() -> void: _busy = [-9.0, false]


static func _off() -> bool:
	if absf(Run.time - _busy[0]) > .4: _busy = [Run.time, not Daytime.open_air() or Daytime.pinned() or Hired.alone() or Missing.on() and Missing.state() in ["race", "push", "home"]]
	return _busy[1]


static func nightly(id: String) -> bool: return id in DaytimeData.NIGHTLY


## A quest has them in the middle of something: nobody leaves you alone with it to go to bed.
static func needed(id: String) -> bool:
	if Lamps.hurry(id) or Kite.hurry(id) or Nest.hurry(id) or Flow.hurry(id) or Herd.hurry(id) or Drop.hurry(id) or Thaw.hurry(id) or Missing.hurry(id) or Props.hurry(id): return true
	return Commission.busy(id) or Skies.feasting() or Storm.on() and Storm.state() == "work"


## Should this one be indoors now?
static func due(id: String) -> bool:
	if nightly(id): return not Daytime.night()
	if _off() or needed(id) or id in DaytimeData.UP.get(Run.zone.def.id, []): return false
	var k := float(absi(hash(id)) % 100) / 100
	var h := Daytime.hour()
	return h >= DaytimeData.IN_FROM + k * DaytimeData.IN_OVER or h < DaytimeData.OUT_FROM + k * DaytimeData.OUT_OVER


## The door they go in by: their own, or the nearest; INF when there is none near.
static func door(id: String, at: Vector2) -> Vector2:
	var own := Settle.home_of(id)
	if own != null: return own.step()
	if KarmaData.HOMES.has(id) and Run.zone.def.id == "hub": return Vector2(KarmaData.HOMES[id][0], KarmaData.HOMES[id][1])
	var best := Vector2.INF
	for d in Settle.doors: if d.storey == 0 and (best == Vector2.INF or at.distance_to(d.step()) < at.distance_to(best)): best = d.step()
	for q in Run.zone.map.get("turned", []):
		if int(q[5]) != 0 or minf(q[2], q[3]) < 200: continue
		var way := Transform2D(deg_to_rad(q[4]), Vector2(q[0], q[1]))
		var o := way.affine_inverse() * at
		var p := way * Vector2(clampf(o.x, -q[2] / 2.0, q[2] / 2.0), clampf(o.y, -q[3] / 2.0, q[3] / 2.0))
		if best == Vector2.INF or at.distance_to(p) < at.distance_to(best): best = p
	return best if best != Vector2.INF and at.distance_to(best) < DaytimeData.HOUSE else Vector2.INF


## Nobody would see them go or come.
static func unseen(p: Vector2) -> bool: return Run.P == null or p.distance_to(Run.P.position) > DaytimeData.UNSEEN


## Who lives, or keeps shop, behind a door.
static func owner(d: Settle.Door) -> String:
	return HomeData.WHO.get(d.home, DaytimeData.KEEPS.get(d.home, d.home))      # (in the capital a door is called by its house)


## Their own door, shut while they sleep. (Never with you inside.)
static func lock(id: String, shut: bool) -> void:
	for d in Settle.doors:
		if owner(d) != id: continue
		if shut and not d.locked and (Run.P == null or not d.indoors(Run.P.position)):
			d.turn(false)
			d.locked = true
			d.say = DaytimeData.SHUT
			d.set_meta("bed", true)
		elif not shut and d.has_meta("bed"):
			d.locked = false
			d.say = SettleData.LOCKED
			d.remove_meta("bed")


## You are in their house: they don't leave you there alone.
static func hosts(id: String) -> bool:
	var d := Settle.home_of(id)
	return d != null and Run.P != null and d.indoors(Run.P.position)


## Is whoever lives there asleep? (No light in that window.)
static func dark_door(id: String) -> bool: return Run.people.get(id, {}).get("abed", false)


## What they have to say of being up, once a night ("" if nothing).
static func says(id: String) -> String:
	if not Daytime.night() or not DaytimeData.SAYS.has(id): return ""
	var told: Dictionary = Save.d.get("night_said", {})
	if int(told.get(id, -1)) == Daytime.day(): return ""
	told[id] = Daytime.day()
	Save.d.night_said = told
	return DaytimeData.SAYS[id]


## Is this big building's gate shut for the night?
static func hall_shut(to: String) -> bool: return Daytime.night() and to in DaytimeData.HALLS

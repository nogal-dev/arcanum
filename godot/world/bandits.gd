class_name Bandits
## The outlaws (v0.65; numbers in data/bandit_data.gd): their camps, how they fight beside the creatures' mind
## (creatures.gd asks here first), surrender, and the three answers you can give someone who yields.

static func T(s: String) -> String: return TranslationServer.translate(s)


## The kind of creature, creatures and people alike.
static func kind(type: String) -> Dictionary:
	return BanditData.KINDS[type] if BanditData.KINDS.has(type) else WorldData.ENEMIES[type]


## Which of a zone's packs is a camp now (-1 when none, or the camp is broken and nobody has moved in yet).
static func camp_pack(zone_id: String) -> int:
	var c = BanditData.CAMPS.get(zone_id)
	if c == null or broken(zone_id): return -1
	return c.pack


static func broken(zone_id: String) -> bool:
	return float(Save.d.get("camps", {}).get(zone_id, -1e9)) + BanditData.BROKEN_DAYS * KarmaData.DAY > Save.d.played


## Where a zone's camp stands (its pack's place); null when the zone has none.
static func camp_at(zone_id: String):
	var c = BanditData.CAMPS.get(zone_id)
	if c == null: return null
	var sp: Dictionary = WorldData.ZONES[zone_id].spawns[c.pack]
	return Vector2(sp.x, sp.y)


## The camp itself (Cartographer v933, tools/carto/camp.cjs): tents, fire, crates and palisade, live or broken, with
## their solids (tall ones block magic too). Laid in the zone under the people.
static func lay_camp(zone: Zone) -> void:
	var at = camp_at(zone.def.id)
	if at == null or zone.has_node("Camp"): return
	var stage := "broken" if broken(zone.def.id) else "live"
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/camp/camp.json"))
	var node := Node2D.new()
	node.name = "Camp"
	node.z_index = 1  # over the zone picture, under the people
	var s := Sprite2D.new()
	s.texture = load("res://assets/camp/camp-%s.png" % stage)
	s.scale = Vector2.ONE * TroubleArt.SCALE
	node.add_child(s)
	var sq := TroubleArt.TILE
	var origin: Vector2 = at - Vector2(data.w, data.h) * sq / 2
	for k in ["tall", "low"]:
		var b := StaticBody2D.new()
		b.collision_layer = Zone.L_WALK | (Zone.L_MAGIC if k == "tall" else 0)
		b.collision_mask = 0
		for o in data.solids[stage]:
			if o.kind != k: continue
			var cs := CollisionShape2D.new()
			var r := RectangleShape2D.new()
			r.size = Vector2(o.w, o.h) * sq
			cs.shape = r
			cs.position = origin + Vector2(o.x + o.w / 2.0, o.y + o.h / 2.0) * sq - at
			b.add_child(cs)
		node.add_child(b)
	node.position = at
	zone.add_child(node)


## A camp's people where its pack would have been, the chief as its elite.
static func populate(world: GameWorld, zone_id: String, at: Vector2, lvl: int) -> void:
	var c: Dictionary = BanditData.CAMPS[zone_id]
	_camp_bark = -1e9
	var kinds: Array = c.kinds
	_alarm[zone_id] = -1.0
	# the way in faces where you come from (the zone's entry)
	var entry: Array = WorldData.ZONES[zone_id].spawn
	var way := (Vector2(entry[0], entry[1]) - at).angle()
	var watch := false
	var side := 1.0
	for k in kinds.size():
		var role: String = BanditData.ROLE.get(kinds[k], "fire")
		if role == "fire" and kinds[k] != "chief" and not watch:
			role = "watch"
			watch = true
		var spot: Array = BanditData.SPOTS[role]
		var a: float = way + spot[1] * (side if role in ["edge", "fire"] else 1.0)
		if role in ["edge", "fire"]: side = -side
		var e := Enemy.make(kinds[k], at + Vector2.from_angle(a) * spot[0] * TroubleArt.TILE, lvl, "elite" if kinds[k] == "chief" else "normal")
		e.role = role
		e.camp = zone_id
		if kinds[k] == "cultist" and c.has("cult"):
			e.def = e.def.duplicate(true)
			for atk in e.def.attacks: atk.el = c.cult
		world.add_creature(e)


## What outlaws think of you here, as they see it.
static var _friendly := [-1e9, "", false]
static var _camp_bark := -1e9
## When each camp's alarm was raised (-1: not yet).
static var _alarm := {}
static func friendly(zone_id: String) -> bool:
	if Run.time - _friendly[0] < .5 and _friendly[1] == zone_id: return _friendly[2]
	_friendly = [Run.time, zone_id, _friendly_now(zone_id)]
	return _friendly[2]


static func _friendly_now(zone_id: String) -> bool:
	return Karma.view(zone_id, BanditData.FACTION)[1] == BanditData.FRIENDLY and Karma.tally(zone_id, BanditData.FACTION).fame >= KarmaData.FAME[-2][0]


## One frame of a person's mind before the creatures' own. True when it has done everything this frame.
static func update(e: Enemy, dt: float, d: float, zone: Zone) -> bool:
	var P := Run.P
	# the assassin: faint until you are near, or it has struck
	if e.def.get("hidden", false) and e.hidden_t >= 0:
		e.hidden_t = -1.0 if (e.aggro and d < BanditData.HIDDEN_NEAR) or e.hp < e.max else 0.0
	if e.yielded == "asking":
		e.move(dt, Vector2.ZERO, zone)
		# walk away and they slip off
		if d > BanditData.YIELD_LEAVE: _away(e)
		return true
	if e.yielded == "tied":
		e.move(dt, Vector2.ZERO, zone)
		return true
	if e.yielded == "going":
		e.fade -= dt * .8
		var away := (e.position - P.position).normalized()
		e.move(dt, away * e.sp, zone)
		if e.fade <= 0: _away(e)
		return true
	# the camp's alarm: whoever sees you first shouts, and the rest come a moment later
	if e.camp != "":
		var raised: float = _alarm.get(e.camp, -1.0)
		if e.aggro and raised < 0:
			_alarm[e.camp] = Run.time
			e.say(T(BanditData.ALARM_LINES[floori(Run.rand() * 3) % 3]))
		elif not e.aggro and raised >= 0 and Run.time - raised > BanditData.ALARM_DELAY and P.hp > 0 and d < 1300:
			e.aggro = true
	# below a third of their health they may give up (once)
	if not e.yield_rolled and e.hp < e.max * BanditData.YIELD_AT and e.hp > 0:
		e.yield_rolled = true
		if Run.rand() < (BanditData.YIELD_CHIEF if e.def.id == "chief" else BanditData.YIELD_CHANCE):
			e.yielded = "asking"
			e.aggro = false
			e.say(T(BanditData.YIELD_LINES[floori(Run.rand() * BanditData.YIELD_LINES.size()) % BanditData.YIELD_LINES.size()]))
			Run.toast(T("{name} yields. Go to them to decide what happens.").format({"name": e.shown_name()}), Color("#e8d8c0"))
			return true
	# outlaws who like you leave you alone, until you strike one
	if not e.provoked and friendly(Save.d.zone):
		# one of the camp speaks at a time
		if d < KarmaData.NEAR and Run.time - e.bark_at > KarmaData.BARK_GAP and Run.time - _camp_bark > BanditData.SAY_SECS + 1:
			e.bark_at = Run.time
			_camp_bark = Run.time
			e.say(T(BanditData.FRIENDLY_BARKS[floori(Run.rand() * 3) % 3]))
		e.aggro = false
		var h := Vector2(e.hx - e.x, e.hy - e.y)
		e.move(dt, (h / h.length() * e.sp * .4) if h.length() > 20 else Vector2.ZERO, zone)
		return true
	return false


## The yielding one, nearest you (for talking).
static func asking_near(at: Vector2, r := 70.0) -> Enemy:
	for e in Run.E:
		if e.yielded == "asking" and e.hp > 0 and e.position.distance_to(at) < r: return e
	return null


## They leave the zone alive: no kill, no word.
static func _away(e: Enemy) -> void:
	e.yielded = "gone"
	e.hp = 0
	e.no_death = true
	camp_check(e)


## The dialogue with someone who yields (Quests.talk asks here for "foe").
static func talk(close: Callable) -> Dictionary:
	var e := asking_near(Run.P.position, 200)
	if e == null:
		close.call()
		return {}
	var chief: bool = e.def.id == "chief"
	var opts := []
	for o in [BanditData.SPARE, BanditData.BIND, BanditData.FINISH]:
		opts.append({"label": T(o.label), "fn": func():
			choose(e, o)
			close.call()})
	return {"name": e.shown_name(), "role": T("Outlaw"), "c": e.def.c, "portrait": e.def.person,
		"text": T(BanditData.CHIEF_TALK if chief else BanditData.YIELD_TALK), "options": opts}


## What you chose for them.
static func choose(e: Enemy, o: Dictionary) -> void:
	var z: String = Save.d.zone
	Karma.shift(o.karma)
	Karma.word(z, o.word, o.n, BanditData.FACTION, o.get("all", false))
	if o == BanditData.SPARE:
		e.yielded = "going"
		e.fade = 1.0
		e.say(T(BanditData.SPARE_LINE))
	elif o == BanditData.BIND:
		e.yielded = "tied"
		Combat.enemy_died(e)
		Run.toast(T(BanditData.BIND_LINE).format({"name": e.shown_name()}), Color("#e8d8c0"))
		camp_check(e)
	else:
		e.yielded = ""
		e.hp = 0
		Run.toast(T(BanditData.FINISH_TOAST), Color("#c97060"))
	Save.save()


## A camp whose last fighter is down, tied or gone is broken.
static func camp_check(gone: Enemy) -> void:
	if gone.camp == "" or broken(gone.camp): return
	for o in Run.E:
		if o != gone and o.camp == gone.camp and o.hp > 0 and o.yielded in ["", "asking"]: return
	var camps: Dictionary = Save.d.get("camps", {})
	camps[gone.camp] = Save.d.played
	Save.d.camps = camps
	Karma.word(Save.d.zone, "bad", BanditData.CAMP_WORD, BanditData.FACTION)
	if Run.zone != null and Run.zone.has_node("Camp"):
		var old: Node = Run.zone.get_node("Camp")
		old.name = "OldCamp"
		old.queue_free()
		lay_camp.call_deferred(Run.zone)
	Run.toast(T(BanditData.CAMP_TOAST).format({"camp": T(BanditData.CAMPS[gone.camp].name)}), Color("#ffd76a"))
	Save.save()

class_name Bandits
## The outlaws (v0.65; numbers in data/bandit_data.gd): their camps, how they fight beside the creatures' mind
## (creatures.gd asks here first), surrender, and the three answers you can give someone who yields.

static func T(s: String) -> String: return TranslationServer.translate(s)


## The kind of creature, creatures and people alike.
static func kind(type: String) -> Dictionary:
	if DeepData.FOES.has(type): return DeepData.FOES[type]
	if DoorData.FOES.has(type): return DoorData.FOES[type]
	if BeaconData.FOES.has(type): return BeaconData.FOES[type]
	if HermitData.FOE.has(type): return HermitData.FOE[type]
	if LampData.FOES.has(type): return LampData.FOES[type]
	if HuntData.FOES.has(type): return HuntData.FOES[type]
	return BanditData.KINDS[type] if BanditData.KINDS.has(type) else WorldData.ENEMIES[type]


## Which of a zone's packs is a camp now (-1 when none, or the camp is broken and nobody has moved in yet).
static func camp_pack(zone_id: String) -> int:
	var c = BanditData.CAMPS.get(zone_id)
	if c == null or broken(zone_id): return -1
	return c.pack


static func broken(zone_id: String) -> bool:
	return ReedNight.burnt(zone_id) or float(Save.d.get("camps", {}).get(zone_id, -1e9)) + BanditData.BROKEN_DAYS * KarmaData.DAY > Save.d.played


## Where a zone's camp stands (its pack's place); null when the zone has none.
static func camp_at(zone_id: String):
	var c = BanditData.CAMPS.get(zone_id)
	if c == null: return null
	var sp: Dictionary = WorldData.ZONES[zone_id].spawns[c.pack]
	return Vector2(sp.x, sp.y)


## A camp's scene (Cartographer v934 'campLarge', tools/carto/camp.cjs): its parts per stage, in squares of the scene.
static func scene(zone_id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://assets/camp/%s.json" % zone_id))


## A point of the scene (in squares) in the world, the scene centred on the camp.
static func spot(at: Vector2, data: Dictionary, p) -> Vector2:
	return at + (Vector2(p.x, p.y) - Vector2(data.w, data.h) / 2.0) * TroubleArt.TILE


## Its fire, by whose light they see at night.
static func fire(zone_id: String) -> Vector2:
	var data := scene(zone_id)
	return spot(camp_at(zone_id), data, data.stages.live.fire)


## The camp itself: tents, fire, the lookout, the cart, the loot, horses, the palisade; live or broken, with their
## solids (tall ones block magic too). Laid in the zone under the people.
static func lay_camp(zone: Zone) -> void:
	var at = camp_at(zone.def.id)
	if at == null or zone.has_node("Camp"): return
	var stage := "broken" if broken(zone.def.id) else "live"
	var data := scene(zone.def.id)
	var node := Node2D.new()
	node.name = "Camp"
	node.z_index = 1  # over the zone picture, under the people
	var s := Sprite2D.new()
	s.texture = load("res://assets/camp/camp-%s-%s.png" % [zone.def.id, stage])
	s.scale = Vector2.ONE * TroubleArt.SCALE
	node.add_child(s)
	for k in ["tall", "low"]:
		var b := StaticBody2D.new()
		b.collision_layer = Zone.L_WALK | (Zone.L_MAGIC if k == "tall" else 0)
		b.collision_mask = 0
		for o in data.stages[stage].solids:
			if o.kind != k: continue
			var cs := CollisionShape2D.new()
			var r := RectangleShape2D.new()
			r.size = Vector2(o.w, o.h) * TroubleArt.TILE
			cs.shape = r
			cs.position = spot(at, data, {"x": o.x + o.w / 2.0, "y": o.y + o.h / 2.0}) - at
			b.add_child(cs)
		node.add_child(b)
	node.position = at
	zone.add_child(node)


## A camp's people where its pack would have been, the chief as its elite, each in their place: the chief by the
## fire, a sentry in the way in, archers on either side of the clearing, the assassin behind the furthest tent,
## the cultist by another, the rest around the fire.
static func populate(world: GameWorld, zone_id: String, at: Vector2, lvl: int) -> void:
	var c: Dictionary = BanditData.CAMPS[zone_id]
	_camp_bark = -1e9
	_alarm[zone_id] = -1.0
	var data := scene(zone_id)
	var live: Dictionary = data.stages.live
	var fire := spot(at, data, live.fire)
	var gate := spot(at, data, live.entrance)
	var inward := (fire - gate).normalized()
	var across := inward.orthogonal()
	var T_ := TroubleArt.TILE
	var tents: Array = live.tents.map(func(t): return spot(at, data, t))
	tents.sort_custom(func(x, y): return x.distance_to(gate) > y.distance_to(gate))
	var other: Vector2 = tents[mini(1, tents.size() - 1)]
	var places := {
		"fire": [fire - inward * T_ * 1.4, fire + across * T_ * 1.5, fire - across * T_ * 1.5],
		"watch": [gate - inward * T_ * .6],
		"edge": [fire + across * T_ * 3.6, fire - across * T_ * 3.6],
		"tents": [tents[0] + (tents[0] - fire).normalized() * T_ * 1.3],
		"tent": [other + (fire - other).normalized() * T_ * 1.3],
	}
	var kinds: Array = c.kinds
	var watch := false
	for k in kinds.size():
		var role: String = BanditData.ROLE.get(kinds[k], "fire")
		if role == "fire" and kinds[k] != "chief" and not watch:
			role = "watch"
			watch = true
		var free: Array = places[role]
		var where: Vector2 = free.pop_front() if free.size() > 1 else free[0]
		var e := Enemy.make(kinds[k], where, lvl, "elite" if kinds[k] == "chief" else "normal")
		e.role = role
		e.camp = zone_id
		# the sentry and the archers look out, the rest into the fire or about the camp
		var out_ := role in ["watch", "edge"]
		Sight.give(e, (where - fire).angle() if out_ else (gate - where).angle() if role in ["tents", "tent"] else (fire - where).angle(), .85 if out_ else .5)
		# (the sentry and whoever walks between the tents carry a lantern: it only shines when it is dark)
		e.wits.lamp = role in ["watch", "tent"]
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


## One of those who like you, and whom you haven't struck.
static func is_friend(e: Enemy) -> bool: return not e.provoked and (friendly(Save.d.zone) or (e.camp == OpenDoor.CAMP and OpenDoor.dealt()) or (e.camp == BeaconData.CAMP and Beacon.polite()))
static func forget() -> void: _friendly = [-1e9, "", false]


## The alarm of a camp, raised by something other than seeing you.
static func alarm(camp: String) -> void:
	if float(_alarm.get(camp, -1.0)) < 0: _alarm[camp] = Run.time
static func quiet(camp: String) -> void: _alarm.erase(camp)
static func alarmed(camp: String) -> bool: return float(_alarm.get(camp, -1.0)) >= 0
## How long ago.
static func since_alarm(camp: String) -> float: return Run.time - float(_alarm.get(camp, Run.time))


static func _friendly_now(zone_id: String) -> bool:
	return Karma.view(zone_id, BanditData.FACTION)[1] == BanditData.FRIENDLY and Karma.tally(zone_id, BanditData.FACTION).fame >= KarmaData.FAME[-2][0]


## One frame of a person's mind before the creatures' own. True when it has done everything this frame.
static func update(e: Enemy, dt: float, d: float, zone: Zone) -> bool:
	var P := Run.P
	if OpenDoor.mind(e, dt, zone) or ReedNight.mind(e, dt, zone) or Beacon.mind(e, dt, zone): return true
	# the assassin: faint until you are near, or it has struck
	if e.def.get("hidden", false) and e.hidden_t >= 0:
		e.hidden_t = -1.0 if (e.aggro and d < BanditData.HIDDEN_NEAR) or e.hp < e.max else 0.0
	if e.yielded == "asking":
		e.move(dt, Vector2.ZERO, zone)
		# walk away and they slip off
		if d > BanditData.YIELD_LEAVE: _away(e)
		return true
	if e.yielded == "tied":
		e.move(dt, Grip.tow(e), zone)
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
			var at = camp_at(e.camp)
			var inside: bool = at != null and P.position.distance_to(at) < BanditData.INSIDE * TroubleArt.TILE
			var lines: Array = BanditData.ALARM_LINES if inside else BanditData.AMBUSH_LINES if at != null else ReedWords.ALARM if e.camp == ReedData.CAMP else DoorWords.ALARM
			e.say(T(lines[floori(Run.rand() * lines.size()) % lines.size()]))
		elif not e.aggro and raised >= 0 and Run.time - raised > BanditData.ALARM_DELAY and P.hp > 0 and d < 1300:
			e.aggro = true
	# below a third of their health they may give up (once)
	if not e.yield_rolled and e.hp < e.max * BanditData.YIELD_AT and e.hp > 0:
		e.yield_rolled = true
		var chance := BanditData.YIELD_CHIEF if e.def.id == "chief" else BanditData.YIELD_CHANCE
		if e.def.id == "chief" and Guild.contract_on("c_rope"): chance = GuildData.ROPE_CHIEF_YIELD
		if Run.rand() < chance:
			e.yielded = "asking"
			e.aggro = false
			e.say(T(BanditData.YIELD_LINES[floori(Run.rand() * BanditData.YIELD_LINES.size()) % BanditData.YIELD_LINES.size()]))
			Run.toast(T("{name} yields. Go to them to decide what happens.").format({"name": e.shown_name()}), Color("#e8d8c0"))
			return true
	# outlaws who like you leave you alone, until you strike one
	if is_friend(e):
		# one of the camp speaks at a time
		if d < KarmaData.NEAR and Run.time - e.bark_at > KarmaData.BARK_GAP and Run.time - _camp_bark > BanditData.SAY_SECS + 1:
			e.bark_at = Run.time
			_camp_bark = Run.time
			e.say(T(BanditData.FRIENDLY_BARKS[floori(Run.rand() * 3) % 3]))
		e.aggro = false
		var h := Vector2(e.hx - e.x, e.hy - e.y)
		e.move(dt, (h / h.length() * e.sp * .4) if h.length() > 20 else Vector2.ZERO, zone)
		if not e.wits.is_empty(): e.rotation_face = lerp_angle(e.rotation_face, h.angle() if h.length() > 20 else float(e.wits.face), dt * 4)
		return true
	# whoever hasn't noticed you goes by their eyes and ears (world/sight.gd)
	if not e.wits.is_empty() and not e.aggro: return Sight.mind(e, dt, zone)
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
		"text": T(BanditData.CHIEF_TALK if chief else BeaconWords.YIELDS if e.role == "lisle" else BanditData.YIELD_TALK), "options": opts}


## What you chose for them.
static func choose(e: Enemy, o: Dictionary) -> void:
	var z: String = Save.d.zone
	# (eleven people in one night: each counts for less, but the one by the door)
	var k := DoorData.SHARE if e.camp == OpenDoor.CAMP and e.role != "rook" else ReedData.SHARE if e.camp == ReedData.CAMP else BeaconData.PART if e.camp == BeaconData.CAMP else 1.0
	Karma.shift(o.karma * k)
	Karma.word(z, o.word, o.n * k, BanditData.FACTION, o.get("all", false))
	if o == BanditData.SPARE:
		e.yielded = "going"
		e.fade = 1.0
		# (what they know of the roads, for letting them go)
		var news := Rumours.from_foe() if e.def.id != "cultist" and e.role != "rook" else ""
		e.say(news if news != "" else T(BanditData.SPARE_LINE))
		Guild.on_spared(e)
	elif o == BanditData.BIND:
		e.yielded = "tied"
		Guild.on_bound(e)
		Combat.enemy_died(e)
		Run.toast(T(BanditData.BIND_LINE).format({"name": e.shown_name()}), Color("#e8d8c0"))
		camp_check(e)
	else:
		e.yielded = ""
		e.hp = 0
		Run.toast(T(BanditData.FINISH_TOAST), Color("#c97060"))
		Guild.rope_fail()
	Save.save()


## A camp whose last fighter is down, tied or gone is broken.
static func camp_check(gone: Enemy) -> void:
	if gone.camp == OpenDoor.CAMP: return OpenDoor.out(gone)
	if gone.camp == ReedData.CAMP: return ReedNight.out(gone)
	if gone.camp == BeaconData.CAMP: return Beacon.out(gone)
	if gone.camp == "" or broken(gone.camp): return
	for o in Run.E:
		if o != gone and o.camp == gone.camp and o.hp > 0 and o.yielded in ["", "asking"]: return
	Guild.on_camp_broken(gone.camp)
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

class_name OpenDoor
extends Node2D
## "The open door", the quarry's second quest (v0.118, docs/zona-cantera-misiones.md §2; places and numbers in DoorData, words in
## DoorWords, who says what in OpenDoorTalk): the night at the bottom of the pit. Somebody is opening the mine; you go down in the
## dark (world/night.gd), and they see what the light falls on (world/sight.gd). If they see you, the quarrymen come down too, and
## some of them may not come up. Rook, by the door, has something to offer. By day it lays what is left of all that.
##
## Save.d.open_door: state "" (not yet), "night", "done"; end "unseen", "seen" or "deal"; few: their camp was already broken; seen: the
## alarm was raised; deal: you gave Rook his nights; rook "tied", "free" or "dead"; out: who is out of it and how, {id: [how, x, y]};
## dead: the quarrymen who died; at: when it ended (Save.d.played); turned: what the lie brought has come; half: "there", "taken";
## opened: the mine stood open before that night.

## The night, or what is left of it: {world, zone, adit, down, fires, scene, st, charge, look, runner, tap, tip, beat, talk, near...}.
static var w := {}
static var _full = null
const ZONE := QuarryData.ZONE
const CAMP := DoorData.CAMP

var _over_node: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * DoorData.T
static func _d() -> Dictionary:
	var d = Save.d.get("open_door")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.open_door = {}
	Save.d.open_door.merge({"state": "", "end": "", "few": false, "seen": false, "deal": false, "rook": "", "out": {}, "killed": 0, "dead": [], "at": 0.0, "turned": false, "half": "", "told": false, "opened": false})
	_full = Save.d.open_door
	return Save.d.open_door
static func state() -> String: return Save.d.open_door.get("state", "") if Save.d.get("open_door") is Dictionary else ""
static func end() -> String: return Save.d.open_door.get("end", "") if state() == "done" else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and Run.zone == w.zone
static func night() -> bool: return state() == "night"
## The barrier is down at the pit and nobody has looked over it properly yet.
static func due() -> bool: return state() == "" and Quarry.state() == "held" and Save.d.quests.get(QuarryData.QUEST, {}).get("state", "") == "done"
static func dealt() -> bool: return night() and _d().deal
static func charging() -> bool: return on() and night() and w.charge
## Everything is settled and they are all down there with you.
static func over() -> bool: return on() and night() and w.scene != ""
static func fell(id: String) -> bool: return Save.d.get("open_door") is Dictionary and Save.d.open_door.get("dead", []).has(id)
static func turned() -> bool: return end() == "deal" and _d().turned
static func families() -> int: return 2 if end() == "unseen" else 1 if end() == "seen" else 0


## Those who are here or not by how it ended: whoever came back to live in the row, and Rook on his rope.
static func absent(id: String) -> bool:
	match id:
		"hedda": return families() < 1
		"wilmot": return families() < 2
		"rook": return not end() in ["unseen", "seen"] or _d().rook != "tied"
	return false


## Had you been in the mine before anybody told you it was shut?
static func been() -> bool: return Save.d.get("went", []).has("deep1") or Save.d.seals.has("stone") or not Save.d.get("deep", {}).get("way", {}).is_empty()


## How the mine's door is: "closed", with the blocks the quarrymen put there; "forced"; or "gap", as they leave it afterwards. If
## they want nothing to do with you, nobody stops the outlaws, who open it all the same.
static func door() -> String:
	var d := _d()
	if Colossus.works(): return "working"
	if d.state == "done": return "forced" if d.end == "deal" else "gap"
	if d.state == "night" or d.opened or been(): return "forced"
	if Karma.hostile(ZONE) or (Quarry.razed() and Quarry.state() == "" and not Quarry._d().fetched): return "forced"
	return "closed"


## A way you can't take now, and why ("" if you can).
static func holds(ex: Dictionary) -> String:
	if Run.zone == null or Run.zone.id != ZONE: return ""
	if ex.to == "deep1":
		if night(): return DoorWords.NOT_IN
		return DoorWords.SHUT if door() == "closed" else ""
	return DoorWords.NOT_NOW if night() else ""


## Nothing lives in the pit, not even its guardian: since the barrier went down, until that night is over.
static func empty_pit(zone_id: String) -> bool: return zone_id == ZONE and (night() or (state() == "" and Quarry.state() == "held"))


# ---------------------------------------------------------------- laying it out

## Before anybody is laid out (Quarry.lay): what the days have brought.
static func time_passes() -> void:
	if end() == "deal" and not _d().turned and Save.d.played - float(_d().at) >= DoorData.TURNS * KarmaData.DAY: _turn()


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	Bandits.quiet(CAMP)
	if zone.id != ZONE: return
	var a: Array = zone.map.quest.adit
	w = {"world": world, "zone": zone, "adit": Vector2(a[0], a[1]), "down": deg_to_rad(a[2]), "fires": [], "scene": "", "st": 0.0, "charge": false, "look": {}, "runner": {}, "cut": 0.0,
		"t": 0.0, "tap": 0.0, "spark": 0.0, "tip": 0.0, "lamp": true, "talk": {"t": 4.0, "i": 0}, "call": 6.0, "ladder": _wall(zone, sq(DoorData.LADDER)), "door": door()}
	var d := _d()
	if state() == "" and w.door == "forced": d.opened = true
	if night(): _night(world, zone)
	elif d.state == "done": _day(world, zone)
	var view := OpenDoor.new()
	view.name = "OpenDoor"
	view.z_index = 1
	zone.add_child(view)


## The nearest wall down to the bottom of the pit: [a point on its lip, which way down, how much ground its face takes].
static func _wall(zone: Zone, p: Vector2) -> Array:
	var o := Heights._outlines(zone)
	var best := [p, Vector2.DOWN, 40.0]
	var bd := INF
	for e in o.edges:
		if Heights.level(zone, (e[0] + e[1]) / 2 + e[2] * 30) > .5: continue
		var q := Geometry2D.get_closest_point_to_segment(p, e[0], e[1])
		if q.distance_to(p) < bd:
			bd = q.distance_to(p)
			best = [q, e[2], o.walls[e[3]]]
	return best


static func _night(world: GameWorld, zone: Zone) -> void:
	var d := _d()
	Sight.night = true
	Sight.lamps = lamps
	Night.faint = glimmers
	Night.lay(zone)
	for i in DoorData.FIRES.size():
		var f := {"i": i, "c": sq(DoorData.FIRES[i]), "lit": true, "k": 1.0, "miss": 0.0, "who": null, "times": 0}
		f.body = Spire._stand_in(world, f.c, .7, "night-fire")
		f.body.set_meta("fire", i)
		w.fires.append(f)
	var lv := int(Rules.zone_levels(ZONE)[1])
	for q in DoorData.WATCH:
		if d.few and not q.get("seven", false): continue
		var how: Array = d.out.get(q.id, [""])
		if how[0] in ["dead", "free"]: continue
		var e := Enemy.make(q.kind, sq(q.at), lv)
		e.camp = CAMP
		e.role = q.id
		Sight.give(e, deg_to_rad(q.face), q.sweep, {"stays": q.get("stays", false), "route": q.get("route", []).map(func(p): return sq(p)), "far": DoorData.DAZZLED if q.has("fire") else 1.0})
		if q.has("lamp"): e.wits.lamp = q.lamp if not q.lamp.is_empty() else SightData.LANTERN
		if q.has("fire"): e.pose = "sit"
		if how[0] == "tied":
			e.yielded = "tied"
			e.position = Vector2(how[1], how[2])
			e.wits.found = true      # (the others are back in their places, and would find them at once)
		world.add_creature(e)
		if q.get("high", false):      # (up on a block)
			e.set_meta("mask", e.collision_mask)
			e.collision_mask = 0
	for m in Mates.people():
		var post: Array = DoorData.POSTS[m.id]
		m.position = sq(post)
		m.home = m.position
		m.look = deg_to_rad(post[2])
		m.set_meta("look", m.look)
		m.holds = "pick" if m.id in ["roald", "merrin", "aila", "thora"] else ""
		m.brave = 1
		m.arm = DoorData.ARM
		m.frail = DoorData.FRAIL
		m.bait = DoorData.BAIT
		m.clumsy = DoorData.CLUMSY
		m.lasts = DoorData.BLEED if DoorData.MORTAL.has(m.id) else 0.0
	if not d.told: w.scene = "open"


## By day: what that night left.
static func _day(_world: GameWorld, _zone: Zone) -> void:
	var d := _d()
	if turned():
		var lv := int(Rules.zone_levels(ZONE)[1])
		# (not any more, once they go down for what woke with them: world/colossus.gd)
		for q in (DoorData.LOOSE if Colossus.state() == "" else []): w.world.add_creature(Enemy.make(q[0], sq([q[1], q[2]]), lv))
		var b := Mates.by("berit")
		if b != null:
			b.position = sq(DoorData.BY_GRAVE)
			b.home = b.position
			b.look = deg_to_rad(DoorData.BY_GRAVE[2])
			b.set_meta("look", b.look)


## Three days of a door left open: they came up at night, and Ansel was by the stakes.
static func _turn() -> void:
	var d := _d()
	d.turned = true
	d.half = "there"
	if not d.dead.has("ansel"): d.dead.append("ansel")
	People.add("dunstan", "turned")
	Save.save()


# ---------------------------------------------------------------- the light

static func beat() -> float:
	var k := fmod(w.t, DoorData.BEAT)
	return maxf(exp(-k * 5) * smoothstep(0, .06, k), .7 * exp(-(k - .32) * 6) if k > .32 else 0.0)


static func lamps() -> Array:
	var out := []
	if not on(): return out
	for f in w.fires:
		var F: Array = DoorData.FIRE
		if f.k > .02: out.append([f.c, F[0] * (.45 + .55 * f.k) * (1.3 if w.charge else 1.0), F[1] * f.k * (1 + .05 * sin(w.t * 9 + f.i * 2) + .04 * sin(w.t * 23 + f.i)), null, F[2]])
	if w.lamp: out.append([sq(DoorData.LAMP), DoorData.LAMP_LIGHT[0], DoorData.LAMP_LIGHT[1], null, DoorData.LAMP_LIGHT[2]])
	for id in DoorData.LAMPS:
		var m := Mates.by(id)
		if m != null and m.mind != "gone" and (w.charge or w.scene in ["count", "end"]): out.append([m.position + Vector2.from_angle(m.look) * 12, DoorData.LAMPS[id][0], DoorData.LAMPS[id][1], null, "#ffc98a"])
	if not w.runner.is_empty() and w.runner.a > 0: out.append([w.runner.p, 210.0, w.runner.a, null, "#ffd09a"])
	return out


## What shines too little to be seen by: the lump that beats, a spark, the lamp the quarrymen keep covered.
static func glimmers() -> Array:
	var out := []
	if not on(): return out
	var b := beat()
	if b > .03: out.append([sq(DoorData.CRATE), 150.0, b * .55, null, "#ff5a2a"])
	if w.spark > 0: out.append([sq(DoorData.LAMP) + Vector2(-60, -70), 110.0, w.spark * 5, null, "#ffe9b0"])
	out.append([sq(DoorData.POSTS.thora) + Vector2(20, -20), 230.0, .34, null, "#ffb870"])
	return out


static func is_stand_in(e: Enemy) -> bool: return e.trouble == "night-fire"
static func hit(e: Enemy, el: String, _form: String) -> void:
	if not on() or w.fires.is_empty(): return
	var f: Dictionary = w.fires[int(e.get_meta("fire"))]
	if f.lit and DoorData.DOUSES.has(el):
		f.lit = false
		f.miss = 0.0
		f.who = null
		f.times += 1
		Sound.play("hit_steam", f.c, 0, .8)
		Run.ring(f.c.x, f.c.y, 46, Color("#cfd6dc"), .8)
		Run.ring(f.c.x, f.c.y, 74, Color("#8d949c"), 1.1)
	elif not f.lit and DoorData.LIGHTS.has(el): _relit(f)


static func _relit(f: Dictionary) -> void:
	f.lit = true
	f.who = null
	Sound.play("hit_fire", f.c, -6, .8)
	Run.ring(f.c.x, f.c.y, 40, Color("#ffb060"), .5)


## Somebody misses the light, leaves their place and comes to give it back, with their back to everything else.
static func _fires(dt: float) -> void:
	for f in w.fires:
		f.k = move_toward(f.k, 1.0 if f.lit else 0.0, dt * (1.3 if f.lit else 3.0))
		if f.lit or w.scene != "" or Bandits.alarmed(CAMP) or dealt(): continue
		f.miss += dt
		if f.who != null and is_instance_valid(f.who) and Sight.aware(f.who) and not f.who.wits.errand.is_empty(): continue
		if f.miss < DoorData.MISSED: continue
		f.miss = -1.5
		f.who = Sight.call_over(f.c, DoorData.MISSED_FAR, {"secs": DoorData.RELIGHT, "say": DoorWords.DOUSED, "done": func(e: Enemy):
			if not on() or f.lit: return
			_relit(f)
			e.say(T(DoorWords.RELIT[randi() % DoorWords.RELIT.size()]))})


# ---------------------------------------------------------------- the outlaws

static func who(role: String) -> Enemy:
	for e in Run.E: if e.camp == CAMP and e.role == role: return e
	return null
static func rook() -> Enemy: return who("rook")


## What the night changes in their minds (Bandits.update asks first). True when that is all for this frame.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if e.camp != CAMP or not on(): return false
	# (it is over: whoever is left sits where they are)
	if w.scene in ["count", "end"] and e.yielded != "going":
		e.move(dt, Grip.tow(e), zone)
		return true
	if e.role != "rook" and e.yielded == "" and not e.aggro and Bandits.alarmed(CAMP) and Bandits.since_alarm(CAMP) > DoorData.ROUSED[0] + DoorData.ROUSED[1] * (absi(hash(e.role)) % 100) / 100.0: e.aggro = true
	if e.role == "edge" and e.yielded == "" and _comes_down(e, dt, zone): return true
	# (off the block, by the side you are on)
	if e.has_meta("mask") and (e.aggro or e.yielded != ""):
		if e.aggro: e.move(dt, e.position.direction_to(Run.P.position) * e.sp * 1.6, zone)
		if not zone.bad_step(e.position, e.r + 1):
			e.collision_mask = e.get_meta("mask")
			e.remove_meta("mask")
		return true
	if e.role != "rook" or e.yielded in ["tied", "going"]: return false
	if e.yielded == "asking":
		e.move(dt, Vector2.ZERO, zone)      # (he doesn't slip off however far you go)
		return true
	if e.aggro: Bandits.alarm(CAMP)
	if Bandits.alarmed(CAMP):
		e.aggro = false
		_tips(e, dt, zone)
		return true
	return false


## The one on the edge, once there is an alarm: along the step to the rope ladder, and down it. (Up there with you, he fights.)
static func _comes_down(e: Enemy, dt: float, zone: Zone) -> bool:
	var top: Vector2 = w.ladder[0] - w.ladder[1] * 16
	var foot: Vector2 = w.ladder[0] + w.ladder[1] * (w.ladder[2] + 26)
	if e.has_meta("climb"):
		var k: float = e.get_meta("climb") + dt / DoorData.CLIMB
		e.position = top.lerp(foot, minf(1, k))
		e.rotation_face = (-w.ladder[1] as Vector2).angle()
		e.set_meta("climb", k)
		if k >= 1: e.remove_meta("climb")
		return true
	if not Bandits.alarmed(CAMP) or Heights.level(zone, e.position) < .5 or (Heights.level(zone, Run.P.position) > .5 and e.position.distance_to(Run.P.position) < 520): return false
	e.aggro = true
	var to := top - e.position
	if to.length() < 24:
		e.set_meta("climb", 0.0)
		Sound.play("creak", top, -2, 1.3)
		return true
	e.move(dt, Creatures.steer(e, to.normalized(), zone) * e.sp * 1.5, zone)
	return true


## With the alarm up, Rook tips the crate down the hole, as much of it as he can, and sits on what is left to wait.
static func _tips(e: Enemy, dt: float, zone: Zone) -> void:
	var to := sq(DoorData.CRATE) + DoorData.TIPS_AT - e.position
	e.pose = ""
	if w.tip <= 0 and to.length() > 16:
		e.rotation_face = lerp_angle(e.rotation_face, to.angle(), minf(1, dt * 8))
		e.move(dt, Creatures.steer(e, to.normalized(), zone) * e.sp * 1.3, zone)
		return
	e.move(dt, Vector2.ZERO, zone)
	if w.tip <= 0: e.say(T(DoorWords.TIPS))
	var was: float = w.tip
	w.tip += dt
	e.rotation_face = lerp_angle(e.rotation_face, -.3, minf(1, dt * 8))
	e.pose = "pick1" if w.tip < .8 else "pick2" if w.tip < 1.2 else "sit"
	if was < .8 and w.tip >= .8:
		Sound.play("hit_earth", e.position, 4, .6)
		Sound.play("groan", e.position, 0, 1.2)
		Run.shake = maxf(Run.shake, .15)
	if w.tip > 1.8:
		e.yielded = "asking"
		e.yield_rolled = true
		e.wits.quiet = true
		e.pose = "sit"
		e.rotation_face = PI / 2


## One staple more: that is what you hear from the door.
static func _rook(dt: float) -> void:
	w.spark = maxf(0, w.spark - dt)
	var e := rook()
	if e == null or e.yielded != "" or w.scene != "" or Bandits.alarmed(CAMP): return
	if e.wits.mood != "calm" and not dealt():
		e.pose = ""
		return
	var was := fmod(w.tap, DoorData.TAP)
	w.tap += dt
	var k := fmod(w.tap, DoorData.TAP)
	e.pose = "pick1" if k < DoorData.TAP - .3 else "pick2"
	if was < DoorData.TAP - .3 and k >= DoorData.TAP - .3:
		Sound.play("hit_steel", e.position, -9, 1.7 + .1 * sin(w.tap))
		w.spark = .12


## Two by a fire, when nothing is up.
static func _chatter(dt: float) -> void:
	if Bandits.alarmed(CAMP): return
	w.talk.t -= dt
	if w.talk.t > 0: return
	w.talk.t = 1.0
	for i in DoorData.FIRES.size():
		if sq(DoorData.FIRES[i]).distance_to(Run.P.position) > 560 or not w.fires[i].lit: continue
		var two: Array = Run.E.filter(func(e): return e.camp == CAMP and Sight.aware(e) and e.wits.mood == "calm" and e.pose == "sit" and e.position.distance_to(w.fires[i].c) < 130)
		if two.size() < 2: continue
		var said: Array = DoorWords.CHATTER[int(w.talk.i) % DoorWords.CHATTER.size()]
		w.talk.i += 1
		w.talk.t = randf_range(9, 14)
		two[0].say(T(said[0]))
		Run.after(2.6, func(): if on() and is_instance_valid(two[1]) and Sight.aware(two[1]) and two[1].wits.mood == "calm": two[1].say(T(said[1])))
		return


## One of them is out of it (Bandits.camp_check): tied up, gone or dead; what you did stays done if you have to come back.
static func out(e: Enemy) -> void:
	if not night() or e.role == "": return
	var d := _d()
	var how := "tied" if e.yielded == "tied" else "free" if e.yielded in ["gone", "going"] else "dead"
	if d.out.get(e.role, [""])[0] == how: return
	d.out[e.role] = [how, e.position.x, e.position.y]
	if how == "dead" and e.role != "rook": d.killed += 1
	if e.role == "rook": d.rook = how
	Save.save()


## Rook has nothing more to say and nobody is left standing (or nobody ever knew).
static func _settled() -> bool:
	if not _d().out.has("rook"): return false
	return not _d().seen or not Run.E.any(func(e): return e.camp == CAMP and e.hp > 0 and e.yielded in ["", "asking"])


# ---------------------------------------------------------------- it goes wrong

## They have seen you: Thora shouts, and everybody goes down but Berit.
static func _seen() -> void:
	var d := _d()
	if d.rook == "deal": d.rook = ""
	if not d.seen: Run.call_out(T("Thora"), T(DoorWords.NOW), sq(DoorData.GATE), Color(Quests._npc("thora").c))
	d.seen = true
	d.deal = false
	w.charge = true
	Sound.play("heart", Run.P.position, 2, .7)
	var k := 0
	for id in DoorData.CHARGE:
		var m := Mates.by(id)
		if m == null or m.mind == "gone": continue
		m.brave = 2
		m.fear = 0.0
		m.sp = MateData.RUN
		m.mind = "go"
		m.to = DoorData.CHARGE_WAY.map(func(q): return sq(q) + Vector2((k % 3 - 1) * 26, (k % 2) * 22 - 11))
		m.cd = randf_range(.2, 1.4)
		var i := k
		# (not all at once, or nobody would understand a word)
		if k < DoorWords.DOWN_IT.size(): Run.after(.4 + k * 2.0, func(): if charging() and is_instance_valid(m) and m.standing(): m.say(DoorWords.DOWN_IT[i % DoorWords.DOWN_IT.size()], true))
		k += 1
	Save.save()


static func _charge(dt: float) -> void:
	for id in DoorData.CHARGE:
		var m := Mates.by(id)
		if m != null and m.mind == "stay": m.mind = "follow"
	for m in Mates.people():
		if m.mind == "down" and m.lasts > 0 and not m.has_meta("told"):
			m.set_meta("told", true)
			Run.toast(T(DoorWords.FELL).format({"name": T(Quests._npc(m.id).name)}), Color("#ff9a6a"))
		elif m.mind != "down" and m.has_meta("told"): m.remove_meta("told")
	_ties(dt)


## Whoever gives up and you don't get to, a quarryman ties up, once there is nobody to fight.
static func _ties(dt: float) -> void:
	for e in Run.E:
		if e.camp != CAMP or e.yielded != "asking" or e.role == "rook": continue
		e.set_meta("asks", float(e.get_meta("asks", 0.0)) + dt)
		if e.get_meta("asks") < DoorData.TIES or t_talks(e): continue
		var m: Mate = null
		var best := 900.0
		for o in Mates.people():
			if not o.standing() or o.foe != null or o.id == "berit" or o.position.distance_to(e.position) >= best: continue
			best = o.position.distance_to(e.position)
			m = o
		if m == null: continue
		if best > 42:
			m.mind = "go"
			m.to = [e.position]
			continue
		m.mind = "follow"
		m.to = []
		m.say(DoorWords.TIED_ONE[randi() % DoorWords.TIED_ONE.size()])
		e.yielded = "tied"
		Combat.enemy_died(e)
		out(e)


## (you are deciding about that one yourself)
static func t_talks(e: Enemy) -> bool: return Run.mode != "play" or e.position.distance_to(Run.P.position) < 110


## Whoever fell and nobody covered (Mates): they stay there.
static func dies(m: Mate) -> void:
	if Beacon.died(m): return
	m.mind = "gone"
	m.dead = true
	if not night() and not Colossus.fighting(): return
	Colossus.died(m.id)
	var d := _d()
	if not d.dead.has(m.id): d.dead.append(m.id)
	Run.toast(T(DoorWords.DIED).format({"name": T(Quests._npc(m.id).name)}), Color("#c97060"))
	Sound.play("heart", m.position, 4, .5)
	for id in DoorWords.THEY_SEE:
		var o := Mates.by(id)
		if o != null and o.standing():
			o.say(DoorWords.THEY_SEE[id], true)
			break
	Save.save()


## Those of yours on the ground who won't last (for the arrow at the edge of the screen).
static func calls() -> Array: return Mates.people().filter(func(m): return m.mind == "down" and m.lasts > 0) if charging() or Colossus.fighting() else []


# ---------------------------------------------------------------- it is over

## They all come together at the door: the eight of them, the crate, and whoever is tied.
static func _finish() -> void:
	var d := _d()
	w.scene = "count"
	w.st = 0.0
	w.charge = false
	w.lamp = true
	Grip.let_go()
	Run.fade = 1.6
	for m in Mates.people():
		if m.mind == "gone": continue
		m.hp = m.max
		m.fear = 0.0
		m.wind = 0.0
		m.holds = ""
		if DoorData.DOWN.has(m.id):
			m.position = sq(DoorData.DOWN[m.id])
			m.home = m.position
			m.look = deg_to_rad(DoorData.DOWN[m.id][2])
			m.set_meta("look", m.look)
		m.mind = "stay"
		m.to = []
	Run.P.position = sq(DoorData.DOWN_YOU)
	Run.PR = []
	Run.TE = []
	for e in Run.E:
		if e.camp != CAMP: continue
		e.aggro = false
		if d.rook == "free" and not d.seen:
			# (two whistles, and off they went, those you had tied too)
			d.out[e.role] = ["free", 0, 0]
			e.no_death = true
			e.hp = 0
		elif e.yielded in ["", "asking"]:
			e.yielded = "tied"
			d.out[e.role] = ["tied", e.position.x, e.position.y]
	Save.save()


static func _voice(id: String, text: String) -> void:
	var m := Mates.by(id)
	if m != null and m.standing(): m.say(text, true)


## Whoever still can says it, of these.
static func _some(ids: Array) -> String:
	for id in ids: if Mates.by(id) != null and Mates.by(id).standing(): return id
	return "thora"


## Somebody counts; and there is one more, up on the ledge, with a lamp, who sees it all, cuts the rope and runs.
static func _count(dt: float) -> void:
	var was: float = w.st
	w.st += dt
	var d := _d()
	var at := func(t: float) -> bool: return was < t and w.st >= t
	var way: Array = DoorData.RUNNER.map(func(q): return sq(q))
	var r: Dictionary = w.runner
	if at.call(1.4): _voice(_some(["merrin", "aila"]), DoorWords.COUNT_FREE if d.rook == "free" and not d.seen else DoorWords.COUNT[bool(d.few)])
	if at.call(4.6): _voice(_some(["aila", "jory"]), DoorWords.UP_THERE)
	if at.call(4.2): w.runner = {"p": way[0], "look": 0.0, "a": 0.0, "go": 1, "v": 128.0, "walked": 0.0, "cut": 0.0}
	if at.call(5.2): glance([w.ladder[0] + Vector2(20, 40)], 5.6)
	if not r.is_empty():
		var back: bool = w.st > 10.2
		if back and r.v < 150:
			r.v = 235.0
			r.go = way.size() - 2
		r.a = move_toward(r.a, 1.0, dt * 2) if not back or r.go >= 0 else 0.0
		if r.go >= 0 and r.go < way.size():
			var to: Vector2 = way[r.go] - r.p
			var by := minf(to.length(), r.v * dt)
			r.p += to.normalized() * by
			r.walked += by
			r.look = lerp_angle(r.look, to.angle(), minf(1, dt * 9))
			if to.length() < 3: r.go += -1 if back else 1
		elif not back: r.look = lerp_angle(r.look, (w.ladder[1] as Vector2).angle(), minf(1, dt * 5))
		for t in [8.6, 9.0, 9.4]:
			if at.call(t):
				Sound.play("hit_steel", r.p, -6, 1.5)
				r.cut = .2
		r.cut = maxf(0, r.cut - dt)
	if at.call(9.5): Sound.play("creak", w.ladder[0], 2, 1.4)
	if w.st > 9.5: w.cut = minf(1, w.cut + dt * 2.2)
	if at.call(9.95): Sound.play("hit_plant", w.ladder[0], 0, .7)
	if at.call(12.6): _voice(_some(["roald"]), DoorWords.LET_HIM if Mates.by("roald") != null and Mates.by("roald").standing() and d.dead.is_empty() else DoorWords.CUT)
	if at.call(15.0):
		w.scene = "end"
		w.runner = {}
		Run.talk_now = {"npc": "thora", "at": Run.time}


# ---------------------------------------------------------------- the first look, from above

static func _open(dt: float) -> void:
	var was: float = w.st
	w.st += dt
	var few: bool = _d().few
	var at := func(t: float) -> bool: return was < t and w.st >= t
	if at.call(1.0): _voice("roald", DoorWords.V_LIGHT)
	if at.call(2.6): glance([sq(DoorData.FIRES[1]), sq(DoorData.FIRES[2]), sq(DoorData.LAMP)], 1.5, 1.0)
	if at.call(4.4): Run.call_out(T("Merrin"), T(DoorWords.V_COUNT[few]), sq(DoorData.POSTS.merrin), Color(Quests._npc("merrin").c))
	if at.call(9.4): Run.call_out(T("Dunstan"), T(DoorWords.V_OPEN), sq(DoorData.POSTS.dunstan), Color(Quests._npc("dunstan").c))
	if w.st > 4 and w.look.is_empty():
		w.scene = ""
		_d().told = true
		Run.talk_now = {"npc": "thora", "at": Run.time + .3}
		Save.save()


## The view goes to these points, one after another, and comes back; you wait.
static func glance(pts: Array, each := 1.9, trip := .9) -> void: w.look = {"pts": pts, "t": 0.0, "each": each, "trip": trip}
static func glancing() -> bool: return on() and not w.look.is_empty()
static func look_away() -> Vector2:
	if not glancing(): return Vector2.ZERO
	var g: Dictionary = w.look
	var t: float = g.t
	var from := Run.P.position
	for p: Vector2 in g.pts:
		if t < g.trip: return from.lerp(p, smoothstep(0, 1, t / g.trip)) - Run.P.position
		t -= g.trip
		if t < g.each: return p - Run.P.position
		t -= g.each
		from = p
	return from.lerp(Run.P.position, smoothstep(0, 1, t / g.trip)) - Run.P.position


# ---------------------------------------------------------------- how it goes on

## You stay with Dunstan until it is dark.
static func dusk() -> void:
	var d := _d()
	d.state = "night"
	d.few = Bandits.broken(ZONE)
	d.opened = d.opened or been()
	Commission.start(DoorData.QUEST)
	People.add("dunstan", "dusk")
	_again(sq(DoorData.YOU))


static func _again(at: Vector2, title := "") -> void:
	var world: GameWorld = w.world
	world.enter_zone(ZONE, at)
	Run.fade = 2.2
	Run.banner.t = 0.0
	if title != "": Run.banner = {"name": T(title), "sub": "", "t": 3.0}


## Rook has his nights: he goes back to his staple, and nobody down there looks at you any more.
static func give_nights() -> void:
	var d := _d()
	var e := rook()
	d.deal = true
	d.rook = "deal"
	for o in Run.E: if o.camp == CAMP:
		o.provoked = false
		o.aggro = false
		if o.yielded in ["tied", "asking"]:
			o.yielded = ""
			d.out.erase(o.role)
		o.wits.sure = 0.0
		o.wits.mood = "calm"
	if e != null: e.wits.quiet = false
	Bandits.forget()
	People.add("rook", "deal")
	Save.save()


## You tell Thora the truth after all: whoever you shook hands with below is on their feet again, and so are they.
static func told() -> void:
	var d := _d()
	d.deal = false
	d.rook = ""
	for o in Run.E: if o.camp == CAMP: o.provoked = true
	Bandits.forget()
	Bandits.alarm(CAMP)


## What you chose for Rook. If one of his sees you tie him up, or worse, that is the end of being quiet.
static func answer(e: Enemy, o: Dictionary) -> void:
	var caught: bool = o != BanditData.SPARE and not _d().seen and Run.E.any(func(x): return x != e and x.camp == CAMP and x.hp > 0 and x.yielded == "" and Sight.sees(x, e.position) > 0)
	Bandits.choose(e, o)
	if o == BanditData.SPARE and not _d().seen:
		e.say("")
		e.say_t = 0.0
		for i in 2: Run.after(.5 + i * .55, func(): if on(): Sound.play("spell_wind", sq(DoorData.CRATE), -4, 2.4))
	People.add("rook", {BanditData.SPARE: "free", BanditData.BIND: "tied", BanditData.FINISH: "dead"}[o])
	if not caught: return
	for x in Run.E: if x.camp == CAMP: x.provoked = true
	Bandits.forget()
	Bandits.alarm(CAMP)


## The night is behind you: dawn, at the barrier.
static func dawn(how: String) -> void:
	var d := _d()
	d.state = "done"
	d.end = how
	d.at = Save.d.played
	var q := Quests.def(DoorData.QUEST)
	Save.d.quests[DoorData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != DoorData.QUEST)
	var xp: int = roundi(q.xp * DoorData.HALF_XP) if how == "deal" else q.xp + (DoorData.EXTRA if how == "unseen" else 0)
	Rules.gain_char_xp(xp)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": xp}), Color("#ffd76a"))
	if DoorData.WORD.has(how): Karma.word(ZONE, "good", DoorData.WORD[how])
	else: Karma.shift(DoorData.LIE)
	# (their camp stands empty: they were all down there)
	var camps: Dictionary = Save.d.get("camps", {})
	camps[ZONE] = Save.d.played
	Save.d.camps = camps
	People.add("thora", "door_" + how)
	_again(sq(DoorData.DAWN), DoorWords.DAWN)


static func now() -> String:
	if not on(): return DoorWords.STEPS.night
	if w.scene in ["count", "end"]: return DoorWords.STEPS.over
	if dealt(): return DoorWords.STEPS.deal
	if not _d().seen: return DoorWords.STEPS.night
	if Run.E.any(func(e): return e.camp == CAMP and e.hp > 0 and e.yielded == "" and e.role != "rook"): return DoorWords.STEPS.charge
	return DoorWords.STEPS.asking if Run.E.any(func(e): return e.camp == CAMP and e.yielded == "asking" and e.role != "rook") else DoorWords.STEPS.rook


static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != ZONE or not night(): return {}
	return {"zone": ZONE, "x": DoorData.YOU[0] * DoorData.T, "y": DoorData.YOU[1] * DoorData.T, "say": DoorWords.BACK}


static func near(p: Vector2) -> String:
	if not on() or w.scene != "": return ""
	if night():
		var e := rook()
		if e != null and e.yielded == "" and not Bandits.alarmed(CAMP) and Bandits.is_friend(e) and e.position.distance_to(p) < 66: return "night:rook"
		return ""
	if w.door == "closed" and p.distance_to(w.adit + Vector2.from_angle(w.down) * 80) < 92: return "night:door"
	for i in _d().dead.size(): if p.distance_to(sq(DoorData.GRAVES[i])) < 54: return "night:grave:%d" % i
	if _d().half == "there" and p.distance_to(sq(DoorData.HALF)) < 56: return "night:half"
	return ""


static func use(what: String) -> void:
	var say := ""
	match what.get_slice(":", 1):
		"door": say = DoorWords.SHUT
		"grave": say = DoorWords.GRAVES[_d().dead[int(what.get_slice(":", 2))]]
		"half":
			_d().half = "taken"
			Artifacts.give("heartbeat")
			say = DoorWords.HALF
			Sound.play("heart", Run.P.position, 2, .9)
			Run.toast(T(DoorWords.HALF_TOAST), Color("#ff9a7a"))
			Save.save()
	if say != "" and QuarryHomes.on(): QuarryHomes.live._say = {"text": T(say), "t": 0.0}


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if not w.look.is_empty():
		w.look.t += dt
		if w.look.t > w.look.pts.size() * (w.look.trip + w.look.each) + w.look.trip: w.look = {}
	if due(): _calls_you(dt)
	if not night(): return
	_fires(dt)
	_rook(dt)
	match w.scene:
		"open": _open(dt)
		"count": _count(dt)
		"":
			_chatter(dt)
			var d := _d()
			# (seen on an earlier try: they are waiting, and it all starts as you step out of the gate)
			if d.seen and not w.charge and (Run.P.position - sq(DoorData.GATE)).dot(Vector2.from_angle(deg_to_rad(142))) > 70: Bandits.alarm(CAMP)
			if Bandits.alarmed(CAMP) and not w.charge: _seen()
			if w.charge: _charge(dt)
			if _settled(): _finish()
	# (with a word given below, whoever has the gate wants to know)
	if dealt() and not w.has("asked") and w.scene == "" and Run.P.position.distance_to(sq(DoorData.GATE)) < 130:
		w.asked = true
		Run.talk_now = {"npc": "thora", "at": Run.time + .3}
	if fmod(w.t, 1.5) < dt:
		for e in Run.E: if e.camp == CAMP and e.yielded == "tied" and _d().out.has(e.role): _d().out[e.role] = ["tied", e.position.x, e.position.y]


## Dunstan, at the stakes, wants you to see something.
static func _calls_you(dt: float) -> void:
	var m := Mates.by("dunstan")
	if m == null: return
	w.call -= dt
	var d := m.position.distance_to(Run.P.position)
	if w.call > 0 or d > 420 or d < 70: return
	w.call = 13.0
	m.say(DoorWords.D_CALL[randi() % DoorWords.D_CALL.size()], true)


## From the test panel, or a test: Dunstan about to tell you; the night, from above; and, already down there, the alarm, Rook taken
## from behind, or each of the ends.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.open_door = {}
	Save.d.troubles.rockslide = {"state": "done", "el": "earth", "fit": "good", "at": 0.0, "razed": false}
	Save.d.quarry = {}
	Quarry._d().merge({"state": "held", "carts": 2, "first": true, "mouths": {"east": "whole", "west": "half", "north": "whole"}}, true)
	Save.d.quests[QuarryData.QUEST] = {"state": "done", "n": 0}
	Save.d.quests.erase(DoorData.QUEST)
	var d := _d()
	if what == "dunstan": return world.enter_zone(ZONE, sq([107.4, 38.2]))
	d.state = "night"
	d.told = what != "night"
	d.seen = what == "charge"
	Save.d.quests[DoorData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [DoorData.QUEST]
	if not what in ["night", "charge", "rook"]:
		if what == "seen": d.dead = ["roald"]
		d.rook = "free" if what == "deal" else "tied"
		d.state = "done"
		d.end = what if what in ["unseen", "seen"] else "deal"
		Save.d.quests[DoorData.QUEST].state = "done"
		d.at = Save.d.played - (0.0 if what != "turned" else DoorData.TURNS * KarmaData.DAY + 1)
	world.enter_zone(ZONE, sq({"rook": [71.4, 41.6], "seen": [103.6, 137.2], "turned": [103.4, 137.6]}.get(what, DoorData.YOU)))


# ---------------------------------------------------------------- how it looks

func _ready() -> void:
	for spec in [["_over_node", 7], ["_words", 8]]:      # (the dark is 6)
		var n := Node2D.new()
		n.z_index = spec[1]
		n.z_as_relative = false
		n.draw.connect(_draw_over if spec[0] == "_over_node" else _draw_words)
		if spec[0] == "_words": n.visibility_layer = GameWorld.LABELS
		add_child(n)
		set(spec[0], n)


func _process(_dt: float) -> void:
	queue_redraw()
	_over_node.queue_redraw()
	_words.queue_redraw()


func _seen_from(p: Vector2, far := 1000.0) -> bool:
	return Run.P != null and (Run.P.position + OpenDoor.look_away()).distance_squared_to(p) < far * far


func _put(n: String, at: Vector2, a := 0.0, k := 1.0, tone := Color.WHITE) -> void:
	var t := Quarry.pic(n)
	draw_set_transform(at, a, Vector2.ONE * k * DoorData.T / 64.0)
	# (the small ones come in the corner of their picture)
	draw_texture(t, -Vector2(96, 96) if n in ["fire", "grave", "lamp-lit", "lamp-out"] else -t.get_size() / 2, tone)
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if get_parent() != Run.zone or w.is_empty(): return
	var d := OpenDoor._d()
	if _seen_from(w.adit, 1300):
		_put("adit-" + w.door, w.adit + Vector2.from_angle(w.down) * 48, w.down - PI / 2)
		if w.door == "forced":
			for q in [["planks", 69.4, 41.0, 24], ["board", 77.0, 41.6, -34], ["staples", 74.2, 41.2, 60], ["block", 78.0, 39.4, 80]]: _put("adit-" + q[0], sq([q[1], q[2]]), deg_to_rad(q[3]))
		if night(): _draw_corner()
	for i in DoorData.FIRES.size():
		var c := sq(DoorData.FIRES[i])
		if d.state == "" or not _seen_from(c): continue
		_put("fire", c)
		var k: float = w.fires[i].k if not w.fires.is_empty() else 0.0
		if k > .02:
			Hearth._flame(self, c, 19 * k, i * 2.0)
			Hearth._flame(self, c + Vector2(6, 4), 10 * k, i * 2.0 + 1)
	if d.state != "" and _seen_from(w.ladder[0], 1200): _draw_ladder()
	if not w.runner.is_empty(): _draw_runner()
	for i in d.dead.size(): if d.state == "done" and _seen_from(sq(DoorData.GRAVES[i])): _put("grave", sq(DoorData.GRAVES[i]), i * .8, 1.5)
	if d.half == "there": _draw_bundle(sq(DoorData.HALF))
	# (a turn of rope from the wheel to his wrists)
	if Run.people.has("rook") and not OpenDoor.absent("rook"):
		var a := sq(DoorData.WHEEL)
		var b: Vector2 = Run.people.rook.at
		for z in [[4.4, Color("#1d140c")], [2.4, Color("#c0a068")]]: draw_polyline(PackedVector2Array([a, a.lerp(b, .5) + Vector2(2, 7), b]), z[1], z[0], true)


## Rook's corner: his lamp on the ground, and the crate with what beats in it.
func _draw_corner() -> void:
	_put("lamp-" + ("lit" if w.lamp else "out"), sq(DoorData.LAMP), .5)
	var c := _crate()
	_put(c.n, c.p + Vector2(4, 6), c.a, 1.0, Color(0, 0, 0, .3))
	_put(c.n, c.p, c.a)


## Which picture the crate is, where, and how it is turned: full, or tipped on its side with him on top.
static func _crate() -> Dictionary:
	var p := sq(DoorData.CRATE)
	if w.tip <= .8 and not (d_seen() and w.scene in ["count", "end"]): return {"n": "ore-full", "p": p, "a": .16}
	return {"n": "ore-tipped", "p": p.lerp(p + DoorData.TIPS_AT + Vector2(0, 14), smoothstep(.8, 1.1, w.tip) if w.tip > 0 else 1.0), "a": 0.0}


static func d_seen() -> bool: return _d().seen


func _draw_bundle(p: Vector2) -> void:
	var b := OpenDoor.beat()
	draw_circle(p + Vector2(3, 5), 13, Color(0, 0, 0, .3))
	draw_circle(p, 13, Color("#2a1c12"))
	draw_circle(p, 11.4, Color("#8a5a38"))
	for i in 4: draw_line(p, p + Vector2.from_angle(i * 1.6 + .4) * 10, Color("#6a4226"), 2)
	draw_circle(p, 4.4, Color("#2a1c12"))
	draw_circle(p, 3.2, Color("#b98a58"))
	if b > .02: draw_circle(p, 22, Color(1, .4, .2, .22 * b))


## From the lip to the foot of the wall; cut, it lies in a heap below.
func _draw_ladder() -> void:
	var a: Vector2 = w.ladder[0] - w.ladder[1] * 9
	var n: Vector2 = w.ladder[1]
	var L: float = w.ladder[2] + 26
	var done: bool = OpenDoor.end() in ["unseen", "seen"]
	var k: float = 1.0 if done else w.cut
	var s := n.orthogonal() * 9
	var from := a + n * L * k * .62
	var long := L * (1 - k * .55)
	for z in [[4.6, Color("#1d140c")], [2.4, Color("#c0a068")]]:
		for q in [-1, 1]: draw_line(from + s * q, from + n * long + s * q + s * q * .3 * k, z[1], z[0])
		for i in 7:
			var p := from + n * long * (i + .5) / 7 + s * .4 * sin(i * 3.0) * k
			var t := s.rotated(.5 * sin(i * 2.1) * k)
			draw_line(p - t * 1.15, p + t * 1.15, z[1], z[0] + 1)
	for q in [-1, 1]:
		draw_circle(a + s * q, 4, Color("#1d140c"))
		draw_circle(a + s * q, 2.6, Color("#7d838c"))


func _draw_runner() -> void:
	var r: Dictionary = w.runner
	var step := "res://assets/people/foes/lookout%s.png" % ("-walk%d" % (1 + int(r.walked / 17) % 2) if r.go >= 0 and r.go < DoorData.RUNNER.size() else "")
	draw_set_transform(r.p, r.look + PI / 2, Vector2.ONE * Player.SPR)
	draw_texture(load(step), Vector2(-71, -72), Color(1, 1, 1, r.a))
	draw_set_transform(Vector2.ZERO)
	if r.cut > 0:
		var u := Vector2.from_angle(r.look)
		draw_line(r.p + u * 14 + u.orthogonal() * 8, r.p + u * 34 - u.orthogonal() * 6, Color("#e8ecf4", r.cut * 5), 3)


## What shines by itself: the veins of what is in the crate, when it beats.
func _draw_over() -> void:
	if get_parent() != Run.zone or w.is_empty() or not night(): return
	var b := OpenDoor.beat()
	if b < .02 or not _seen_from(w.adit, 1300): return
	var c := _crate()
	var t := Quarry.pic(c.n + "-glow")
	_over_node.draw_set_transform(c.p, c.a, Vector2.ONE * DoorData.T / 64.0)
	_over_node.draw_texture(t, -t.get_size() / 2, Color(1, 1, 1, b))
	_over_node.draw_set_transform(Vector2.ZERO)


func _draw_words() -> void:
	if get_parent() != Run.zone or w.is_empty() or Run.quiet or Run.P == null: return
	var key := {"key": Controls.prompt("interact")}
	var say := func(text: String, p: Vector2) -> void: Look.wtext(_words, Look.BODY, 14, tr(text).format(key), p, Color("#ffd76a"))
	if Run.talk_to == "night:rook": say.call(DoorWords.TALK_ROOK, OpenDoor.rook().position + Vector2(0, 44))
	elif Run.talk_to == "night:half": say.call(DoorWords.TAKE_HALF, sq(DoorData.HALF) + Vector2(0, -30))
	elif Run.talk_to.begins_with("night:"): say.call(DoorWords.LOOK, Run.P.position + Vector2(0, 50))

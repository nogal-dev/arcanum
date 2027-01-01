class_name Hired
## Whoever you pay to go with you (v0.169, docs/aventureros.md; numbers in HiredData, words in HiredWords). One at a time, by days, never
## above your own rank. They are one more of those who fight on your side (Mates), with a mind of their own here.
##
## Their time only runs while they are with you: not in a town, nor in what you have to do alone or in silence. On the ground, you lift
## them; if they are finished off they go back hurt, and what you had paid is lost; and if you walk away and leave them lying there, they die,
## and the guild doesn't forget it.
##
## Save.d.hired: {id, left (seconds), mana}, or {} with nobody. In Save.d.adventurers: hurt and sour {id: until when}, buried [ids],
## double (until when everybody charges twice), struck (your name is crossed out), told (the master has said it to you).

static var m: Mate = null
static var off := false            # not with you just now: something you do alone
static var wait := false           # you told them to stay there
static var _going: Mate = null     # on their way home, until out of sight
static var _late := false
static var _lost := 0.0
static var _was := Vector2.ZERO
static var _skill := 0.0
static var _dry := -99.0
static var _warned := -99.0        # when you were told that somebody of yours is on the ground, and when you last tried to go
static var _tried := -99.0
static var _meant := false
static var _fell := false          # it was you who fell

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _d() -> Dictionary:
	if not Save.d.get("hired") is Dictionary: Save.d.hired = {}
	return Save.d.hired
static func who() -> String: return _d().get("id", "")
static func data(id := "") -> Dictionary: return HiredData.WHO[id if id != "" else who()]
static func name_of(id: String) -> String: return T(Quests._npc(id).name)
static func here() -> bool: return m != null and is_instance_valid(m) and not off and who() != ""
static func mana() -> float: return float(_d().get("mana", HiredData.MANA))
## What they have left, in words.
static func time() -> String:
	var mins := ceili(float(_d().get("left", 0.0)) / 60.0)
	return "%d h %02d min" % [mins / 60, mins % 60] if mins >= 60 else "%d min" % mins


# ---------------------------------------------------------------- the deal

static func _until(k: String, id: String) -> bool: return float(Adventurers._of(k, {}).get(id, -1.0)) > Save.d.played
static func hurt(id: String) -> bool: return _until("hurt", id)
static func sour(id: String) -> bool: return _until("sour", id)
static func buried(id: String) -> bool: return Adventurers._of("buried", []).has(id)
static func double() -> bool: return float(Adventurers._of("double", -1.0)) > Save.d.played
static func grateful(id: String) -> bool: return id == "lisbet" and Adventurers._of("sister", "") == "thanked"
static func price(id: String, days := 1) -> int: return roundi(float(HiredData.WHO[id].price) * days * (2.0 if double() else 1.0) * (HiredData.GRATEFUL if grateful(id) else 1.0) * (AdventurerData.OWN if Adventurers.mate() == id else 1.0))
## Whoever is in your group comes for nothing one day in three: how long until the next (0: today).
static func free_in(id: String) -> float: return maxf(0, float(Adventurers.group().get("free_at", -1.0)) - Save.d.played) if Adventurers.mate() == id and not double() else INF


static func pay(id: String, days: int, free := false) -> bool:
	if free:
		if free_in(id) > 0: return false
		Adventurers._d().group.free_at = Save.d.played + AdventurerData.FREE_EVERY * HiredData.DAY
	elif not Purse.spend(price(id, days)): return false
	if who() == id:
		_d().left = float(_d().left) + days * HiredData.DAY
		if _d().has("raised"): _d().raised = float(_d().raised) + days * HiredData.DAY
	else: Save.d.hired = {"id": id, "left": days * HiredData.DAY, "mana": HiredData.MANA}
	People.add(id, "hire")
	_late = false
	Save.save()
	return true


static func reset() -> void:
	m = null
	_going = null
	off = false
	wait = false
	_late = false
	_meant = false
	_fell = false
	_echo = ""
	_warned = -99.0
	_tried = -99.0


## Where they never come: the towns, the guild's pit and every place that is safe or to be gone through alone.
static func apart(zone: Zone) -> bool: return zone.def.get("safe", false)
## And what you do by yourself, out there: a night of its own, a road in the fog, what is done in silence.
static func alone() -> bool:
	return OpenDoor.on() and OpenDoor.night() or ReedNight.mode() != "" or Beacon.mode() == "eve" or Surge.mode() != "" or Spill.mode() != "" or Storm.busy() \
		or Sinking.out() or Witch.mode() == "fight" and Witch.w.trial or Favour.mode() != "" or Quarry.marching() or Colossus.together() or Sled.busy() or Tide.aboard() or Deaf.keeps()


## Waiting by a fire is part of the time you pay for (Daytime).
static func waited(secs: float) -> void: if who() != "": _d().left = maxf(1.0, float(_d().left) - secs)


# ---------------------------------------------------------------- coming in and going out

## (Last of all on entering a zone: you are already in your place.)
static func lay(world: GameWorld, zone: Zone) -> void:
	m = null
	_going = null
	off = false
	wait = false
	_lost = 0.0
	if who() == "" or apart(zone): return
	var id := who()
	var W := data()
	m = Mate.make(id, _beside(zone), load("res://assets/people/town/%s.png" % id), Rules.zone_levels(zone.id)[1])
	m.hire = id
	m.mind = "follow"
	m.brave = 2
	m.max *= W.hp
	m.hp = m.max
	m.frail = W.frail
	m.bait = W.bait
	m.clumsy = W.clumsy
	m.lasts = HiredData.LASTS
	m.look = Run.P.facing()
	Mates.add(world, m)
	if alone(): _away(true)


static func _beside(zone: Zone) -> Vector2:
	var P := Run.P.position
	for r: float in [46.0, 70.0, 100.0]:
		for i in 12:
			var q: Vector2 = P + Vector2.from_angle(TAU * i / 12 + PI / 2) * r
			if not zone.bad_step(q, 13) and not Tide.deep(zone, q) and absf(Heights.level(zone, q) - Heights.level(zone, P)) < .3 and not Run.zone.in_lava(q): return q
	return P


## The zone is being left. Whoever is on their feet comes after you; whoever is on the ground is dead if you meant it, and gets home if not.
static func leave() -> void:
	if m != null and is_instance_valid(m) and who() != "" and m.mind == "down":
		if _meant and not _fell: _dies()
		else: _wounded()
	_meant = false
	_fell = false
	m = null


## Why you can't go out just yet, once: somebody of yours is on the ground. Come back to it and you have chosen.
static func holds() -> String:
	if not here() or m.mind != "down": return ""
	var again := Run.time - _tried > .8 and Run.time - _warned < 40
	_tried = Run.time
	if again:
		_meant = true
		return ""
	if Run.time - _warned > 40: _warned = Run.time
	return T(HiredWords.DOWN_HERE).format({"name": name_of(who())})


static func _away(yes: bool) -> void:
	off = yes
	if yes:
		if not Tide.aboard(): _say("solo", true)
		m.foe = null
		m.mind = "gone"
	else:
		m.position = _beside(Run.zone)
		m.mind = "follow"
		m.alpha = 0.0
		_say("back")


static func _say(k: String, now := false) -> void:
	if m == null or not HiredWords.LINES[k].has(m.hire): return
	var a: Array = HiredWords.LINES[k][m.hire]
	m.say(a[randi() % a.size()], now)


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if _going != null:
		if not is_instance_valid(_going): _going = null
		else:
			_going.alpha = maxf(0, _going.alpha - dt * .3)
			if _going.alpha <= 0:
				Mates.drop(_going)
				_going = null
	if m == null or not is_instance_valid(m) or who() == "": return
	if m.mind != "down" and alone() != off: _away(not off)
	if off:
		m.alpha = maxf(0, m.alpha - dt * 1.6)
		return
	m.alpha = minf(1, m.alpha + dt * 2.5)
	_skill = maxf(0, _skill - dt)
	if m.mind == "down": return
	var d := _d()
	d.mana = minf(HiredData.MANA, mana() + HiredData.MANA / HiredData.REST * (HiredData.IN_FIGHT if Run.fight > 0 else 1.0) * dt)
	d.left = float(d.left) - dt
	if m.hire == "brida": _by_shield()
	elif m.hire == "bastian": _mends()
	if d.left < HiredData.LATE and not _late:
		_late = true
		_say("late", true)
	if d.left <= 0 and Run.fight <= 0:
		Run.toast(T(HiredWords.ENDS).format({"name": name_of(who())}), Color("#cfc9ef"))
		return go_home("over")
	# left behind by something they can't follow you over: they find their own way
	var far := m.position.distance_to(Run.P.position)
	# (or a wall in between, however near: they are walking and get nowhere)
	var stuck := far > HiredData.STUCK and m.position.distance_to(_was) < 60
	if not stuck: _was = m.position
	if wait or m.mind == "down" or far < HiredData.LOST and not stuck or m.foe != null and far < HiredData.FAR: _lost = 0.0
	else:
		_lost += dt
		if _lost > HiredData.LOST_FOR and Run.P.drop.is_empty() and Run.P.hop.is_empty():
			_lost = 0.0
			m.position = _beside(Run.zone)
			m.alpha = 0.0


## They go: said, a few steps, and out of sight.
static func go_home(said: String) -> void:
	if m != null and is_instance_valid(m):
		_say(said, true)
		m.foe = null
		m.brave = 0
		m.mind = "go"
		var way := (m.position - Run.P.position).normalized()
		m.to = [m.position + (way if way != Vector2.ZERO else Vector2.DOWN) * 500]
		_going = m
	m = null
	Save.d.hired = {}
	Save.save()


# ---------------------------------------------------------------- in a fight (asked by Mates)

## What they go for: only what is already after somebody, so they never start a fight for you. Lisbet, what you have just struck.
static func foe(x: Mate) -> Enemy:
	if x != m or wait and Run.fight <= 0: return null
	var best: Enemy = null
	var bd := INF
	for e: Enemy in Run.E:
		if e.hp <= 0 or not e.aggro or e.trouble != "" or e.yielded != "" or Colossus.left_alone(e) or Cage.left_alone(e): continue
		var d := e.position.distance_to(x.position)
		if e.position.distance_to(Run.P.position) > HiredData.LEASH: continue
		if x.hire == "lisbet":
			if d > HiredData.SHOT: continue
			if Run.time - e.angry < HiredData.STRUCK: d *= .2
		if d < bd:
			bd = d
			best = e
	return best


static func act(x: Mate, f: Enemy, d: float, dt: float) -> Vector2:
	var to := (f.position - x.position) / maxf(d, 1)
	var W: Dictionary = HiredData.WHO[x.hire]
	x.look = lerp_angle(x.look, to.angle(), minf(1, dt * 10))
	if x.hire == "hobb":
		if _skill <= 0 and _spend(W.cost, f): _dare(x)
		if d < HiredData.REACH + f.r + x.r:
			if x.cd <= 0:
				x.cd = W.cd
				x.swing = .3
				Combat.deal(f, _hit(W.hit, f), Color("#e8dcc0"), false)
				Sound.play("hit_steel", f.position, -9, randf_range(.8, .95))
			return Vector2.ZERO
		return to * MateData.RUN * .9
	if x.hire == "gorm" or x.hire == "brida":
		if x.hire == "gorm" and _skill <= 0 and d < HiredData.REACH + f.r + x.r and _soft(f) and _spend(W.cost, f): _breaks(x, f)
		if d < HiredData.REACH + f.r + x.r:
			if x.cd <= 0:
				x.cd = W.cd
				x.swing = .3
				Combat.deal(f, _hit(W.hit, f), Color("#e8dcc0"), false)
				Sound.play("hit_steel", f.position, -8, .7 if x.hire == "gorm" else .95)
				if x.hire == "brida" and _echo != "": _gives(x, f)
			return Vector2.ZERO
		# (she, before you, wherever it comes from; and at it, once it is near)
		if x.hire == "brida" and d > 150:
			var post := Run.P.position + (f.position - Run.P.position).normalized() * HiredData.BEFORE
			return (post - x.position).limit_length(1.0) * minf(MateData.RUN, x.position.distance_to(post) * 6)
		return to * MateData.RUN * (.72 if x.hire == "gorm" else .95)
	if x.hire == "bastian":
		if d < HiredData.REACH + f.r + x.r and x.cd <= 0:
			x.cd = W.cd
			x.swing = .3
			Combat.deal(f, _hit(W.hit, f), Color("#e8dcc0"), false)
		var back := Run.P.position - (f.position - Run.P.position).normalized() * HiredData.KEEPS
		return (back - x.position).normalized() * MateData.WALK * 1.2 if x.position.distance_to(back) > 40 else Vector2.ZERO
	if x.cd <= 0:
		x.cd = W.cd
		x.wind = HiredData.WIND_UP
	if d < HiredData.NEAR: return -to * MateData.WALK
	return to * MateData.WALK if d > HiredData.SHOT * .9 else Vector2.ZERO


static func _hit(base: float, f: Enemy) -> float: return base * pow(1.15, f.lvl)


## Their mana for what they do best. (Nothing is said of it until somebody needed it.)
static func _spend(cost: float, f: Enemy) -> bool:
	if f == null: return false
	if mana() < cost:
		if Run.time - _dry > 30:
			_dry = Run.time
			_say("dry")
		return false
	_d().mana = mana() - cost
	_skill = data().skill_cd
	return true


# (Brida) A spell of yours that goes by her shield goes on its way, and leaves something of itself there for her next blow.
static var _echo := ""
static func _by_shield() -> void:
	if _echo != "" or _skill > 0 or m.foe == null: return
	for p in Run.PR:
		if p.team != "player" or p.life <= 0 or p.el == "" or Vector2(p.x, p.y).distance_to(m.position) > HiredData.BY_SHIELD: continue
		if not _spend(data().cost, m.foe): return
		_echo = p.el
		Run.ring(m.x, m.y, 34, Color(MagicData.ELEMENTS[p.el].c), .35)
		Sound.play("block", m.position, -4, 1.3)
		return


static func _gives(x: Mate, f: Enemy) -> void:
	var el := _echo
	_echo = ""
	_say("echo")
	OrbFX.burst(el, f.position, x.look, 1.0, 40)
	Combat.hit_enemy(f, float(MagicData.FORM_BASE.orb.dmg) * HiredData.ECHO, el, Rules.mods_for(el, "orb"), {"form": "orb", "no_proc": true})


## A blow that comes in a line doesn't get past her, if you are behind (Creatures.resolve_tele).
static func covers(t: Dictionary) -> bool:
	if not here() or m.hire != "brida" or not m.standing() or t.kind != "line": return false
	var a := Vector2(t.x, t.y)
	var k := Hits.mate_along(m, a, Vector2(t.x2, t.y2), t.w)
	return k >= 0 and k < Hits.you_along(t.x, t.y, t.x2, t.y2, t.w)


# (Gorm) What is frozen, dazed or cracked, he breaks.
static func _soft(f: Enemy) -> bool: return f.frozen > 0 or f.stun > 0 or float(f.nat.crack) > Run.time
static func _breaks(x: Mate, f: Enemy) -> void:
	_say("break", true)
	x.swing = .3
	x.cd = data().cd
	Combat.deal(f, f.max * (HiredData.BREAKS_BOSS if f.tier == "boss" else HiredData.BREAKS), Color("#ffe0a0"), false)
	Run.ring(f.x, f.y, f.r + 26, Color("#ffe0a0"), .35)
	Run.shake = maxf(Run.shake, .18)
	Sound.play("hit_steel", f.position, 2, .55)


# (Bastian) A stitch as you go.
static func _mends() -> void:
	var P := Run.P
	if _skill > 0 or P.hp <= 0 or P.hp > P.max * HiredData.HEALS_UNDER or m.position.distance_to(P.position) > HiredData.RAISES_FROM: return
	if mana() < data().cost:
		if Run.time - _dry > 30:
			_dry = Run.time
			_say("dry")
		return
	_d().mana = mana() - data().cost
	_skill = data().skill_cd
	P.hp = minf(P.max, P.hp + P.max * HiredData.HEALS)
	var got := "+" + str(roundi(P.max * HiredData.HEALS))
	_say("heal", true)
	Run.txt(P.x, P.y - 40, got, Color("#9fe0a0"), true, 1.4)
	Run.ring(P.x, P.y, 34, Color("#9fe0a0"), .5)
	Run.line(m.x, m.y, P.x, P.y, Color("#d8f0d0"), 2)
	Sound.play("learn", P.position, -10, 1.3)


## You have fallen, and he is there: up, once a day of his (GameWorld).
static func raises() -> bool:
	if not here() or m.hire != "bastian" or not m.standing() or m.position.distance_to(Run.P.position) > HiredData.RAISES_FROM: return false
	var d := _d()
	if d.has("raised") and float(d.raised) - float(d.left) < HiredData.DAY: return false
	d.raised = float(d.left)
	var P := Run.P
	P.hp = P.max * HiredData.RAISES
	P.iframes = 2.0
	m.position = _beside(Run.zone)
	_say("raise", true)
	Run.ring(P.x, P.y, 70, Color("#9fe0a0"), .7)
	Run.shake = maxf(Run.shake, .3)
	Sound.play("heart", P.position, 3, 1.2)
	return true


## Hobb: the shield up and a shout. Everything that hears it goes for him.
static func _dare(x: Mate) -> void:
	_say("dare", true)
	Run.ring(x.x, x.y, HiredData.SHOUT, Color("#ffd9a0", .7), .5)
	Sound.play("block", x.position, -2, .8)
	for e: Enemy in Run.E:
		if e.hp <= 0 or not e.aggro or e.trouble != "" or e.yielded != "" or e.position.distance_to(x.position) > HiredData.SHOUT + e.r: continue
		e.set_meta("dared", Run.time + HiredData.DARED * (HiredData.DARED_BOSS if e.tier == "boss" else 1.0))


## Has he got this one's eye? (Mates.prey)
static func dares(e: Enemy) -> bool: return here() and m.hire == "hobb" and m.standing() and float(e.get_meta("dared", -1.0)) > Run.time


## Lisbet lets go: an arrow, and a good one, that throws it back, if it is what you have just hit.
static func shoot(x: Mate, f: Enemy) -> void:
	var good := _skill <= 0 and Run.time - f.angry < HiredData.STRUCK and _spend(data(x.hire).cost, f)
	Mates.throw_at(x, f, true, _hit(HiredData.WHO[x.hire].hit, f))
	Mates.stones[-1].merge({"arrow": true, "good": good}, true)


static func landed(s: Dictionary) -> void:
	if not s.good: return
	var u: Vector2 = (s.foe.position - s.from).normalized() * HiredData.KNOCK
	Combat.shove(s.foe, u.x, u.y)
	Run.ring(s.at.x, s.at.y, 22, Color("#d8f0b0"), .3)


# ---------------------------------------------------------------- how they look (their own poses are still to be drawn)

static var _pics := {}
static func fallen(id: String) -> Texture2D:
	if not _pics.has(id): _pics[id] = load("res://assets/people/town/%s-down.png" % id)
	return _pics[id]
## Sitting on the ground, and on the way there.
static func seated(id: String, k: float) -> Texture2D:
	if k <= .1: return null
	var n := "%s-%s" % [id, "sit" if k > .7 else "lower"]
	if not _pics.has(n): _pics[n] = load("res://assets/people/town/%s.png" % n)
	return _pics[n]


static func pose(x: Mate, p: String) -> String: return "down" if x.mind == "down" or x.dead else p
## A body that walks, for want of legs.
static func sway(x: Mate) -> float: return sin(x.walked / 13.0) * .07 if x.going.length() > 20 and x.mind != "down" else 0.0


## Hobb's shield, before him (raised and to the front while they are after him); drawn in his own frame, looking up.
static func draw_hands(x: Mate, p: String) -> void:
	if x.hire == "brida" and p != "down": return DeafArt.shield(x)
	if x.hire != "hobb" or p == "down": return
	var up := clampf(_skill / 7.0 * 2.2, 0, 1) if x.foe != null else 0.0
	var at := Vector2(-21, -12).lerp(Vector2(-3, -31), up)
	x.draw_set_transform(Vector2.ZERO, x.look + PI / 2 + sway(x), Vector2.ONE * Player.SPR)
	var c := Color(1, 1, 1, x.alpha)
	var half := Vector2(20, 7.5)
	for q in [[1.0, "#1d140c"], [.86, "#7a5230"], [.7, "#8f6440"]]:
		var pts := PackedVector2Array()
		for k in 25: pts.append(at + Vector2(cos(TAU * k / 24) * half.x * q[0], sin(TAU * k / 24) * half.y * q[0]))
		x.draw_colored_polygon(pts, Color(q[1]) * c)
	x.draw_circle(at, 4.6, Color("#1d140c") * c)
	x.draw_circle(at, 3.4, Color("#a9adb4") * c)


static func arrow(ci: CanvasItem, p: Vector2, way: float, good: bool) -> void:
	var u := Vector2.from_angle(way)
	Shade.line(ci, p + Vector2(4, 9) - u * 13, p + Vector2(4, 9) + u * 13, 2)
	ci.draw_line(p - u * 14, p + u * 12, Color("#1d140c"), 4.4)
	ci.draw_line(p - u * 13, p + u * 11, Color("#d8f0b0") if good else Color("#b08a58"), 2.2)
	ci.draw_colored_polygon(PackedVector2Array([p + u * 17, p + u * 9 + u.orthogonal() * 4, p + u * 9 - u.orthogonal() * 4]), Color("#c9ced6"))


# ---------------------------------------------------------------- on the ground

## Nobody came in time (Mates._down).
static func finished(x: Mate) -> void:
	if x != m: return
	x.dead = true
	x.mind = "gone"
	x.alpha = 0.0
	if x.position.distance_to(Run.P.position) > HiredData.LEFT and Run.P.hp > 0: _dies()
	else: _wounded()
	m = null


static func _mark(k: String, id: String, days: float) -> void:
	var d := Adventurers._d()
	if not d.has(k): d[k] = {}
	d[k][id] = Save.d.played + days * KarmaData.DAY


static func _wounded() -> void:
	var id := who()
	_mark("hurt", id, HiredData.HURT)
	People.add(id, "hire:hurt")
	Save.d.hired = {}
	Run.toast(T(HiredWords.WOUNDED).format({"name": name_of(id)}), Color("#e0a080"))
	Save.save()


static func _dies() -> void:
	var id := who()
	var d := Adventurers._d()
	Save.d.hired = {}
	if not d.has("buried"): d.buried = []
	d.buried.append(id)
	if Adventurers.mate() == id: d.group.mate = ""
	People.add(id, "hire:dead")
	d.double = Save.d.played + HiredData.DOUBLE * KarmaData.DAY
	d.told = false
	Karma.shift(HiredData.KARMA)
	Karma.word("capgate", "bad", HiredData.WORD)
	Run.toast(T(HiredWords.DEAD).format({"name": name_of(id)}), Color("#c97060"))
	Sound.play("heart", Run.P.position, 4, .5)
	if d.buried.size() >= HiredData.NO_BADGE:
		d.struck = true
		d.badge = ""
		d.mine = {}
		Adventurers._page()
		Run.toast(T(HiredWords.STRUCK), Color("#c97060"))
	Save.save()


# ---------------------------------------------------------------- what they see you do

## Something dark, in front of them (Karma.shift): they go, and it gets told.
static func saw(n: float) -> void:
	if n > HiredData.EVIL or not here() or not m.standing() or m.position.distance_to(Run.P.position) > HiredData.SEES: return
	var id := who()
	_mark("sour", id, HiredData.SOUR)
	People.add(id, "hire:sour")
	Karma.word(Run.zone.def.id, "bad", absf(n))
	Run.toast(T(HiredWords.LEFT_YOU).format({"name": name_of(id)}), Color("#c97060"))
	go_home("evil")


# ---------------------------------------------------------------- talk

static func near(p: Vector2) -> String:
	return "hired:talk" if here() and m.standing() and Run.fight <= 0 and m.going.length() < 30 and p.distance_to(m.position) < HiredData.NEAR_TALK else ""
static func calls() -> Array: return [m] if here() and m.mind == "down" else []


static func _bye(close: Callable, s: String) -> Dictionary: return {"label": T(s), "fn": close}
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


## Out there.
static func talk(close: Callable) -> Dictionary:
	var id := who()
	if id == "" or m == null: return {}
	var lines: Array = HiredWords.TALK[id]
	return Quests._say(Quests._npc(id), T(lines[randi() % lines.size()]).format({"t": time()}), [_bye(close, HiredWords.Q_ON),
		{"label": T(HiredWords.Q_COME_ON if wait else HiredWords.Q_WAIT), "fn": func():
			wait = not wait
			m.mind = "stay" if wait else "follow"
			m.home = m.position
			if wait: m.say(HiredWords.STAYS[id], true)
			close.call()},
		{"label": T(HiredWords.Q_HOME), "fn": func():
			go_home("home")
			close.call()}])


## In the hall (AdventurerTalk): {} if there is nothing of this to say.
static func hall(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if who() == id:
		return Quests._say(n, T(HiredWords.PAID[id]).format({"t": time()}), [{"label": T(HiredWords.Q_MORE), "fn": func(): _next(_deal(id, n, "", close, reopen), reopen)},
			{"label": T(HiredWords.Q_ALONE), "fn": func(): _next(Quests._say(n, T(HiredWords.SURE), [{"label": T(HiredWords.Q_SURE), "fn": func():
				Save.d.hired = {}
				Save.save()
				_next(Quests._say(n, T(HiredWords.BYE[id]), [_bye(close, "Farewell")]), reopen)}, _bye(close, "Not now")]), reopen)}, _bye(close, "Farewell")])
	if hurt(id): return Quests._say(n, T(HiredWords.HURT[id]), [_bye(close, "Farewell")])
	if sour(id): return Quests._say(n, T(HiredWords.SOUR[id]), [_bye(close, "Leave")])
	return {}


## The line that opens the deal, for those who can go with you.
static func offer(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Array:
	if Adventurers.badge() == "" or Adventurers.refused() or who() == id: return []
	if AdventurerData.RANKS.find(HiredData.WHO[id].rank) > AdventurerData.RANKS.find(Adventurers.badge()): return [{"label": T(HiredWords.Q_COME), "fn": func(): _next(Quests._say(n, T(AdventurerWords.LOW), [_bye(close, "Farewell")]), reopen)}]
	return [{"label": T(HiredWords.Q_COME), "fn": func():
		_next(Quests._say(n, T(HiredWords.OTHER[id]), [_bye(close, "Farewell")]) if who() != "" else _deal(id, n, "", close, reopen), reopen)}]


static func _deal(id: String, n: Dictionary, said: String, close: Callable, reopen: Callable) -> Dictionary:
	var text := said
	if text == "":
		text = T(HiredWords.ASK[id])
		if double(): text = T(HiredWords.ASK_MORE)
		elif grateful(id): text = T(HiredWords.ASK_LESS)
		elif Adventurers.mate() == id:
			text = T(HiredWords.ASK_OWN[id])
			if free_in(id) > 0: text += " " + T(AdventurerWords.FREE_IN).format({"t": "%d min" % ceili(free_in(id) / 60)})
	text += "\n" + T(PurseData.NOW).format({"c": Purse.say(Purse.coins())})
	var opts := []
	if free_in(id) <= 0: opts.append({"label": T(AdventurerWords.FREE_DAY), "fn": func():
		pay(id, 1, true)
		_next(Quests._say(n, T(HiredWords.HIRED[id]), [_bye(close, "Farewell")]), reopen)})
	for k: int in HiredData.DAYS:
		var c := Purse.say(price(id, k))
		opts.append({"label": T(HiredWords.DAY).format({"c": c}) if k == 1 else T(HiredWords.DAYS).format({"n": k, "c": c}), "fn": func():
			var more := who() == id
			if not pay(id, k): _next(_deal(id, n, T(HiredWords.NO_MONEY), close, reopen), reopen)
			else: _next(Quests._say(n, T(HiredWords.PAID[id]).format({"t": time()}) if more else T(HiredWords.HIRED[id]), [_bye(close, "Farewell")]), reopen)})
	return Quests._say(n, text, opts + [_bye(close, "Not now")])


# ---------------------------------------------------------------- the test panel

static func rehearse(world: GameWorld, what: String) -> void:
	reset()
	Save.d.hired = {}
	Adventurers.rehearse(world, "board")
	Purse._d().coins = maxi(Purse.coins(), 600)
	if what == "money": return
	var id := "lisbet" if what in ["lisbet", "left"] else what if HiredData.WHO.has(what) else "hobb"
	if HiredData.WHO[id].rank == "C": Adventurers._d().badge = "C"
	Save.d.hired = {"id": id, "left": HiredData.DAY, "mana": HiredData.MANA}
	world.enter_zone("quarry", Vector2(100, 138) * 48)
	if HiredData.WHO.has(what): return
	Mates.hurt(m, 1e5, "", m.position + Vector2(0, 40))
	if what == "left":
		_meant = true
		world.enter_zone("hub", Vector2(1500, 1268))

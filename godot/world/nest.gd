class_name Nest
extends Node2D
## "The nest" (v0.145; places and numbers in NestData, words in NestWords, drawing in NestArt). At the top of the Galecrag an old man holds
## an anchor's chain, and at the other end of it is the bird whose wings are the mountain's gusts. He only gets as far as the chain lets
## him; each time she pulls he has to hold her, and then his hands are full. When he is dead, what to do with the chain is up to you: open
## it, nail it to the rock, or bring Corin the young one. The Spire's door has that chain through its rings, and stays shut till then.
##
## Save.d.nest: state "" / "on" / "done"; story: Hesper has told it, with his name; basket "" / "got" / "left"; bat: where it is; ivo "" /
## "fell" / "open"; at: where he lies; stones; told "" / "truth" / "lie" / "late"; told_at; plan "" / "loose" / "nail"; chain "" / "loose" /
## "nailed" / "sold"; when; corin "" / "met" / "asked" / "no" / "yes" / "scared" / "sold"; spoke: what he has heard of it; knot; seen: the row of baskets.

static var w := {}
static var _full = null
var _words: Node2D


static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * NestData.T
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func _is() -> bool: return Save.d.get("nest") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("nest")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.nest = {}
	Save.d.nest.merge({"state": "", "story": false, "basket": "", "bat": [], "ivo": "", "at": [], "stones": false, "told": "", "told_at": 0.0, "plan": "", "chain": "", "when": 0.0, "corin": "", "spoke": "", "knot": false, "dined": false, "seen": false, "called": false, "turn": {}})
	_full = Save.d.nest
	return _full
static func _of(k: String, none: Variant) -> Variant: return Save.d.nest.get(k, none) if _is() else none
static func chain() -> String: return _of("chain", "")
static func told() -> bool: return _of("told", "") in ["truth", "late"]
static func is_it(e: Enemy) -> bool: return e.def.get("id", "") == NestData.WHO
## (Creatures) He is no longer there to be fought.
static func gone(type: String) -> bool: return type == NestData.WHO and _of("ivo", "") != ""
## His name, once he has been called by it, or is dead and you know it.
static func named() -> bool: return _of("called", false) or _of("ivo", "") != "" and (_of("story", false) or told())
static func days() -> int: return floori((Save.d.played - float(_of("when", 0.0))) / KarmaData.DAY)


static func now() -> String:
	var d := _d()
	var s := NestWords.STEPS
	if d.ivo == "": return T(s.up if d.story else s.door)
	if d.ivo == "fell": return T(s.hand)
	if d.chain != "": return T(s.tell if d.told == "" else s.done)
	if d.corin == "yes": return T(s.trap)
	return T(s[d.plan if d.plan != "" else "chain"])


static func begin() -> void:
	if _d().state != "": return
	_d().state = "on"
	Commission.start(NestData.QUEST)
	Save.save()


static func _check() -> void:
	var d := _d()
	if d.state == "done" or d.chain == "" or d.told == "": return
	begin()
	d.state = "done"
	Save.d.quests[NestData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != NestData.QUEST)
	Rules.gain_char_xp(NestData.XP)
	Sound.play("learn")
	Save.save()
## (Purse) How it ended.
static func end() -> String: return chain()


# ---------------------------------------------------------------- what the mountain asks

## What is left of the wind, once she has nobody to beat her wings for: 1, and less each day.
static func breath() -> float:
	if Storm.flown() or Storm.glancing(): return 0.0
	if chain() != "sold": return 1.0
	return NestData.DIES[mini(days(), NestData.DIES.size() - 1)]
## Right under her it goes over your head.
static func eases(p: Vector2) -> float: return NestData.EASES if on() and p.distance_to(sq(NestData.ANCHOR)) < 15 * NestData.T else 1.0


## (GameWorld) The Spire's door has the chain through its rings.
static func holds(ex: Dictionary) -> String:
	if ex.get("to", "") != NestData.SPIRE or not on() or door_free(): return ""
	begin()
	return NestWords.DOOR
static func door_free() -> bool: return chain() != "" or Save.d.seals.has("gales")


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != NestData.ZONE or not Peaks.on(): return
	var d := _d()
	w = {"world": world, "zone": zone, "e": null, "t": 0.0, "mode": "", "hold": 0.0, "pull": 0.0, "was": "", "hands": 1.0, "look": 0.0, "hurt": false, "face": 0.0, "wings": 0.0, "k": 0.0, "work": false, "from": Vector2.ZERO, "ent": null,
		"say": "", "say_t": 0.0, "said": {}, "n": 0, "trap": {}, "clack": 0.0, "guest": Vector2.ZERO}
	for e: Enemy in Run.E: if is_it(e): w.e = e
	if w.e != null:
		w.e.position = sq(NestData.HOME)
		w.e.hx = w.e.position.x
		w.e.hy = w.e.position.y
	# her body, that nobody walks through
	var u := Vector2.from_angle(NestData.MUM_LOOKS)
	# the rim of it, which you go round, but for the way in
	for i in 26:
		var r := Vector2.from_angle(i * TAU / 26) * Vector2(NestData.RIM[0], NestData.RIM[1])
		if (Vector2(NestData.NEST[0], NestData.NEST[1]) + r).distance_to(Vector2(NestData.GAP[0], NestData.GAP[1])) > NestData.GAP_R: Deep._disc(zone, sq(NestData.NEST) + r * NestData.T, NestData.RIM_R, Storeys.walk(0))
	if not Storm.flown(): for q in [[2.8, 50.0], [.9, 92.0], [-1.1, 80.0], [-3.0, 46.0]]: Deep._disc(zone, sq(NestData.MUM) + u * q[0] * NestData.T, q[1], Storeys.walk(0))
	if d.corin == "yes" and d.chain == "": w.trap = {"step": "put", "t": 0.0}
	if d.plan != "" and d.chain in ["", "nailed"]: _iron()
	# (whoever never followed the young one finds her here, and she goes back down to where she steals)
	if d.ivo != "" and d.chain == "" and Chick.state() == "": w.guest = sq(NestData.MUM) + u * 250 + Vector2(-30, 64)
	var v := Nest.new()
	v.name = "Nest"
	v.z_as_relative = false
	v.z_index = 9
	v.visibility_layer = GameWorld.LABELS
	zone.add_child(v)
	NestArt.lay(zone)


## What your magic can work on: the shackle, or the anchor.
static func _iron() -> void:
	_no_iron()
	w.ent = Spire._stand_in(w.world, sq(NestData.ANCHOR if _d().plan == "loose" else NestData.CRACK), .9, "nest-iron")
static func _no_iron() -> void:
	if w.ent != null and is_instance_valid(w.ent):
		Run.E.erase(w.ent)
		w.ent.queue_free()
	w.ent = null


# ---------------------------------------------------------------- his mind

static func alive() -> bool: return on() and w.e != null and is_instance_valid(w.e) and w.e.hp > 0
static func _calls(s: String) -> void:
	Run.calls = Run.calls.filter(func(c): return not c.get("nest", false))
	Run.call_out(T(NestWords.NAME) if named() else T("Tempest Lord"), T(s), w.e.position, Color("#dfe9ee"))
	Run.calls[-1].nest = true


## (Creatures) True if this frame of his is ours.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if not is_it(e) or not on() or e != w.e: return false
	var P := Run.P
	var a := sq(NestData.ANCHOR)
	var L := NestData.CHAIN * NestData.T
	# no farther than the chain goes
	if e.position.distance_to(a) > L:
		e.position = a + a.direction_to(e.position) * L
		e.kx = 0
		e.ky = 0
	var d := P.position.distance_to(e.position)
	if not e.aggro:
		if P.hp > 0 and d < NestData.NOTICES * NestData.T and absf(Heights.level(zone, P.position) - Heights.level(zone, e.position)) < 1:
			e.aggro = true
			begin()
			_calls(NestWords.I_WHO)
	elif P.hp <= 0 or d > NestData.LEAVES * NestData.T:
		e.aggro = false
		e.hp = e.max
		w.look = 0.0
	# she pulls, and he has to hold her
	if w.hold > 0:
		w.face = lerp_angle(w.face, e.position.angle_to_point(a), 1 - exp(-10 * dt))
		e.cd = maxf(e.cd, .8)
		e.move(dt, e.position.direction_to(a) * (NestData.DRAGS if d < 1e4 and e.position.distance_to(a) > 150 else 0.0), zone)
		return true
	if w.look > 0:
		w.look -= dt
		w.face = lerp_angle(w.face, e.position.angle_to_point(P.position), 1 - exp(-5 * dt))
		var i: int = 0 if w.look > NestData.LOOKS - .4 else 1 if w.look > 2.2 else 2
		if not w.said.has("named%d" % i):
			w.said["named%d" % i] = true
			_calls(NestWords.I_NAMED[i])
		e.cd = maxf(e.cd, .9)
		e.move(dt, Vector2.ZERO, zone)
		return true
	if not e.aggro:
		var h := sq(NestData.HOME) - e.position
		w.face = lerp_angle(w.face, e.position.angle_to_point(a), 1 - exp(-3 * dt))
		e.move(dt, h.normalized() * e.sp * .5 if h.length() > 14 else Vector2.ZERO, zone)
		return true
	w.face = lerp_angle(w.face, e.position.angle_to_point(P.position), 1 - exp(-7 * dt))
	# he doesn't tread where her basket is
	var b := basket()
	if b != Vector2.ZERO and e.position.distance_to(b) < NestData.BASKET_R:
		if not w.said.has("basket"):
			w.said.basket = true
			_calls(NestWords.I_BASKET)
		e.move(dt, b.direction_to(e.position) * e.sp * 1.6, zone)
		return true
	# he can't come nearer than the chain lets him: what doesn't reach you, he leaves for later
	for i in e.def.attacks.size():
		if d < e.def.attacks[e.atk_idx % e.def.attacks.size()].range + 16: break
		e.atk_idx += 1
	# whoever comes within reach of his hands
	w.hands -= dt
	if w.hands <= 0 and d < NestData.HANDS + P.r and e.stun <= 0 and e.frozen <= 0:
		w.hands = NestData.HANDS_CD
		var u := e.position.direction_to(P.position)
		var to := e.position + u * (NestData.HANDS + 14)
		Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": to.x, "y2": to.y, "r": 0.0, "w": 26.0, "t": .55, "total": .55, "el": "", "form": "strike", "dmg": e.dmg * 1.2, "who": e.def.id})
	return false


static func basket() -> Vector2:
	var q: Array = _of("bat", [])
	return Vector2(q[0], q[1]) if q.size() == 2 else Vector2.ZERO


## (Combat) With his hands full he can't turn anything away; the rest of the time the wind does it for him.
static func takes(e: Enemy) -> float: return (NestData.TAKES if w.hold > 0 else 1.0 if w.look > 0 else NestData.GUARDS) if on() and is_it(e) else 1.0
static func struck(e: Enemy) -> void: if on() and is_it(e) and w.look > 0 and w.look < NestData.LOOKS - .6: w.look = 0.0


## Each gust is one beat of her wings, and one pull at the chain.
static func _pulls(dt: float) -> void:
	var g: Array = Peaks.gust(sq(NestData.ANCHOR))
	var tied: bool = chain() in ["", "nailed"]
	var starts: bool = g[0] == "warn" and w.was != "warn"
	w.was = g[0]
	w.wings = lerpf(w.wings, 1.0 if g[0] != "" and breath() > 0 else 0.0, 1 - exp(-(4.5 if g[0] != "" else 1.8) * dt))
	w.pull = lerpf(w.pull, 1.0 if tied and (w.hold > 0 or g[0] != "" and not (_of("ivo", "") != "" and chain() == "")) else 0.0, 1 - exp(-9 * dt))
	if w.hold > 0: w.hold -= dt
	if not starts or not alive(): return
	w.hold = NestData.HOLDS
	var e: Enemy = w.e
	if not e.aggro: return
	w.n += 1
	Sound.play("creak", e.position, 4, .5)
	_calls(NestWords.I_HOLD[(w.n - 1) % 3] if w.n % 4 != 0 else NestWords.I_SEES[(w.n / 4 - 1) % 2])
	if w.n == 1: Run.toast(T(NestWords.HANDFUL), Color("#ffe9a8"))
	# the chain between the two goes tight, and takes whoever is on it
	var a := sq(NestData.ANCHOR)
	Run.TE.append({"kind": "line", "x": a.x, "y": a.y, "x2": e.x, "y2": e.y, "r": 0.0, "w": NestData.SNAP_W, "t": NestData.SNAPS, "total": NestData.SNAPS, "el": "", "form": "strike", "dmg": e.dmg * NestData.SNAP_DMG, "who": e.def.id})
	w.snap = NestData.SNAPS


static func _snaps(dt: float) -> void:
	if float(w.get("snap", 0.0)) <= 0: return
	w.snap -= dt
	if w.snap > 0: return
	var P := Run.P
	var a := sq(NestData.ANCHOR)
	Sound.play("hit_steel", (a + w.e.position) / 2 if alive() else a, 3, .6)
	Run.shake = maxf(Run.shake, .3)
	if not alive() or P.iframes > 0: return
	var near_ := Geometry2D.get_closest_point_to_segment(P.position, a, w.e.position)
	if P.position.distance_to(near_) > NestData.SNAP_W + P.r: return
	var u := near_.direction_to(P.position) if near_.distance_to(P.position) > 2 else a.direction_to(w.e.position).orthogonal()
	P.kx += u.x * NestData.SNAP_PUSH
	P.ky += u.y * NestData.SNAP_PUSH
	Run.txt(P.x, P.y - 36, T(NestWords.SNAP), "#ffb09a", true)


## (Combat.enemy_died) He falls, and doesn't let go.
static func fell(e: Enemy) -> void:
	if not is_it(e) or not on() or _d().ivo != "": return
	var d := _d()
	begin()
	d.ivo = "fell"
	d.at = [e.position.x, e.position.y]
	d.face = w.e.position.angle_to_point(sq(NestData.ANCHOR)) if w.e != null else w.face      # (dragged toward her)
	w.hold = 0.0
	Run.TE.clear()
	Run.PR = Run.PR.filter(func(p): return p.get("team", "") != "enemy")
	_calls(NestWords.I_DEAD)
	w.e = null
	Save.save()


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if Run.people.has("corin") and w.trap.is_empty():
		var me: Dictionary = Run.people.corin
		var h = home("corin")
		var to: Vector2 = h if h != null else Vector2(Quests._npc("corin").x, Quests._npc("corin").y)
		if me.at.distance_to(to) > 200 and Run.P.position.distance_to(me.at) > 1000 and Run.P.position.distance_to(to) > 1000: me.at = to
	if w.say != "":
		w.say_t += dt
		if w.say_t > 11 or w.say_t > 3 and Run.P.move != Vector2.ZERO: w.say = ""
	_pulls(dt)
	_snaps(dt)
	_works(dt)
	if not w.trap.is_empty(): _trap(dt)
	if w.guest != Vector2.ZERO and not w.has("fly") and Run.P.position.distance_to(w.guest) < 260:
		w.fly = 0.0
		Sound.play("gust", w.guest, -4, 1.9)
	if w.has("fly"):
		w.fly += dt
		w.guest += Vector2(90, 420) * dt * minf(1, w.fly * 1.4)
		if w.fly > 4:
			w.erase("fly")
			w.guest = Vector2.ZERO


static func say(s: String) -> void:
	w.say = T(s)
	w.say_t = 0.0


## The shackle or the anchor, with your hands: as long as you hold it.
static func _works(dt: float) -> void:
	if not w.work: return
	var P := Run.P
	if not Input.is_action_pressed("interact") and not w.world.test_input.get("hold", false) or P.hp <= 0 or Run.fight > 0:
		w.work = false
		return
	P.kx = 0      # (you have hold of the iron, and it doesn't go anywhere)
	P.ky = 0
	P.position = w.from
	var loose: bool = _d().plan == "loose"
	var blows: bool = Peaks.gust(sq(NestData.ANCHOR))[0] == "blow"
	if loose and blows: w.k = maxf(0, w.k - NestData.SLIPS * dt)
	else: w.k += dt / (NestData.OPENS if loose else NestData.NAILS)
	w.clack -= dt
	if w.clack <= 0 and not (loose and blows):
		w.clack = .8
		Sound.play("hammer" if not loose else "latch", P.position, -3, randf_range(.7, .9))
	if w.k >= 1: settle("loose" if loose else "nailed")


static func is_stand_in(e: Enemy) -> bool: return e.trouble == "nest-iron"
static func hit(e: Enemy, el: String, _form: String) -> void:
	if not on() or _d().plan == "" or Run.time - float(w.get("hit_at", -9.0)) < .3: return
	w.hit_at = Run.time
	if not el in (NestData.OPEN_BY if _d().plan == "loose" else NestData.NAIL_BY):
		if Run.time - float(w.get("not_at", -9.0)) > 6:
			w.not_at = Run.time
			Run.txt(e.x, e.y - 40, T(NestWords.NOT_IRON), "#c9b9a4", true)
		return
	Run.ring(e.x, e.y, 60, Color(MagicData.ELEMENTS[el].c), .4)
	Sound.play("hit_steel", e.position, 0, .8)
	w.k += NestData.BY_MAGIC
	if w.k >= 1: settle("loose" if _d().plan == "loose" else "nailed")


## What becomes of the chain.
static func settle(what: String) -> void:
	var d := _d()
	d.chain = what
	d.plan = ""
	d.when = Save.d.played
	w.work = false
	w.k = 0.0
	_no_iron()
	match what:
		"loose":
			Karma.shift(NestData.FREE_KARMA)
			Run.toast(T(NestWords.OPENED), Color("#e4f0fa"))
			w.wings = 1.0
			Sound.play("gust", sq(NestData.MUM), 4, .7)
			People.add("corin", "nest_loose")
		"nailed":
			Run.toast(T(NestWords.NAILED), Color("#e8dcc0"))
			Sound.play("hit_steel", sq(NestData.CRACK), 3, .5)
			People.add("corin", "nest_nailed")
		"sold":
			Karma.shift(NestData.SOLD_KARMA)
			People.add("corin", "nest_sold")
			Chick.lose()
	Run.shake = maxf(Run.shake, .35)
	if not Save.d.seals.has("gales"):
		Run.toast(T(NestWords.DOOR_FREE), Color("#ffd76a"))
		if what == "loose": Storm.begin()
	_check()
	Save.save()


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or Grip.busy(): return ""
	var d := _d()
	var a := sq(NestData.ANCHOR)
	if w.work: return ""
	if alive():
		var by: float = p.distance_to(w.e.position)
		if d.story and not d.called and w.e.aggro and w.hold <= 0 and by < NestData.CALL * NestData.T: return "nest:call"
		if d.basket == "got" and p.distance_to(a) < 13 * NestData.T and Heights.level(w.zone, p) >= Heights.level(w.zone, a): return "nest:put"
	if Run.fight > 0: return ""
	if not w.trap.is_empty():
		if w.trap.step == "put": return "nest:crown" if p.distance_to(sq(NestData.SPOT)) < NestData.PUT_BY * NestData.T and (Purse.coins() > 0 or Chick._d().buttons > 0) else ""
		if w.trap.step in ["comes", "waits", "hops", "trusts"]: return "nest:shout"
		if w.trap.step != "back": return ""
	if not door_free() and p.distance_to(sq(NestData.DOOR)) < 112: return "nest:door"
	if told() and p.distance_to(sq(NestData.HESPER_DOOR)) < 58 and Save.d.played - float(d.told_at) > KarmaData.DAY * .25: return "nest:basket"
	if p.distance_to(a) > 14 * NestData.T: return ""
	var best := [1e9, ""]
	var add := func(q: Vector2, by: float, what: String) -> void:
		var x := p.distance_to(q)
		if x < by and x < best[0]:
			best[0] = x
			best[1] = what
	if d.ivo != "":
		var at := Vector2(d.at[0], d.at[1])
		if d.ivo == "fell": return "nest:hand" if p.distance_to(at) < 84 else ""
		add.call(at, 76.0, "nest:grave" if d.stones else "nest:stones")
		if d.chain in ["", "nailed"]:
			if d.plan == "loose": add.call(a, 96.0, "nest:shackle")
			elif d.plan == "nail": add.call(sq(NestData.CRACK), 84.0, "nest:hammer")
			else: add.call(sq(NestData.CRACK), 84.0, "nest:chain")
		if not Storm.flown(): add.call(sq(NestData.HEAD), 150.0, "nest:bird")
	return best[1]


static func prompt(what: String) -> String:
	match what:
		"nest:call": return NestWords.P_CALL
		"nest:put": return NestWords.P_PUT
		"nest:hand": return NestWords.P_HAND
		"nest:stones": return NestWords.P_STONES
		"nest:chain": return NestWords.P_CHAIN
		"nest:shackle": return NestWords.P_OPEN
		"nest:hammer": return NestWords.P_NAIL
		"nest:crown": return NestWords.P_CROWN
		"nest:shout": return NestWords.P_SHOUT
	return NestWords.P_LOOK


static func use(what: String) -> void:
	if not on(): return
	var d := _d()
	var P := Run.P
	match what:
		"nest:call":
			d.called = true
			w.look = NestData.LOOKS
			for i in 3: w.said.erase("named%d" % i)
			Run.TE = Run.TE.filter(func(t): return t.get("who", "") != NestData.WHO)
		"nest:put":
			d.basket = "left"
			d.bat = [P.position.x, P.position.y]
			Sound.play("latch", P.position, -6, .8)
			Save.save()
		"nest:hand":
			d.ivo = "open"
			say(NestWords.HAND)
			Run.toast(T(NestWords.FREED), Color("#e8dcc0"))
			Sound.play("creak", P.position, 0, .7)
			Save.save()
		"nest:stones":
			d.stones = true
			Run.fade = 1.2
			say(NestWords.STONES)
			Sound.play("hit_earth", P.position, -4, .8)
			Save.save()
		"nest:grave": say(NestWords.GRAVE)
		"nest:bird": say(NestWords.BIRD[_bird()])
		"nest:door":
			begin()
			say(NestWords.DOOR)
		"nest:basket": say(NestWords.DOOR_BASKET)
		"nest:shackle", "nest:hammer":
			w.work = true
			w.from = P.position
		"nest:crown": _crown()
		"nest:shout": shout()


static func _bird() -> String:
	var c := chain()
	if c == "": return "open" if _d().ivo == "open" else ""
	return c if c != "sold" or days() < 1 else "sold2" if days() < 2 else "sold3"


# ---------------------------------------------------------------- the crown, and the net

static func _crown() -> void:
	if Chick._d().buttons > 0: Chick._d().buttons -= 1
	elif not Purse.spend(1): return
	w.trap = {"step": "back", "t": 0.0, "coin": sq(NestData.SPOT), "at": sq(NestData.SPOT) + Vector2(-60, -1500), "h": 1.0, "face": PI / 2, "net": 0.0}
	Sound.play("coins", w.trap.coin)


static func _step(s: String) -> void:
	w.trap.step = s
	w.trap.t = 0.0


static func _trap(dt: float) -> void:
	var q: Dictionary = w.trap
	if q.step == "put": return
	var P := Run.P
	q.t += dt
	var perch: Vector2 = q.coin + Vector2(-96, -78)
	match q.step:
		"back":
			if P.position.distance_to(q.coin) < NestData.BACK * NestData.T or q.t < 1.2: return
			_step("comes")
			q.from = q.at
			Sound.play("gust", perch, -4, 1.9)
		"comes":
			var k := minf(1, q.t / NestData.COMES)
			var u := 1 - pow(1 - k, 2)
			var was: Vector2 = q.at
			q.at = q.from.lerp(perch, u)
			q.h = 1 - smoothstep(.75, 1.0, k)
			if q.at != was: q.face = (q.at - was).angle()
			if k >= 1:
				_step("waits")
				_corin(NestWords.R_COMES)
		"waits":
			q.face = lerp_angle(q.face, (P.position - q.at).angle(), 1 - exp(-6 * dt))
			if q.t > NestData.WAITS: _step("hops")
		"hops":
			var k := minf(1, q.t / NestData.HOPS)
			q.at = perch.lerp(q.coin + Vector2(-26, -20), k)
			q.h = absf(sin(k * PI * 3)) * .25
			q.face = lerp_angle(q.face, (q.coin - perch).angle(), 1 - exp(-8 * dt))
			if k >= 1: _step("trusts")
		"trusts":
			q.h = 0.0
			q.face = lerp_angle(q.face, (P.position - q.at).angle(), 1 - exp(-5 * dt))
			if q.t < NestData.TRUSTS: return
			_step("net")
			_d().corin = "sold"
			Sound.play("creak", q.at, 3, 1.6)
			Run.shake = maxf(Run.shake, .2)
			Save.save()
		"net":
			if q.t > 2.6 and not q.has("got"):
				q.got = true
				_corin(NestWords.R_GOT)
			if q.t < NestData.SACK: return
			w.trap = {}
			Run.fade = 2.0
			settle("sold")
			Run.talk_now = {"npc": "corin", "at": Run.time + 1.2}
		"flees":
			q.at += Vector2(60, -520) * dt
			q.h = minf(1.4, q.h + dt * 2)
			q.face = -PI / 2
			if q.t > 3: w.trap = {}


static func _corin(s: String) -> void: Run.call_out(T(Quests._npc("corin").name), T(s), Run.people.corin.at if Run.people.has("corin") else sq(NestData.HIDES), Color("#e09a88"))
## She was coming to you, and you have frightened her off.
static func shout() -> void:
	if w.trap.is_empty() or not w.trap.step in ["comes", "waits", "hops", "trusts"]: return
	_step("flees")
	_d().corin = "scared"
	Save.d.chick.wary = true
	Karma.shift(NestData.SCARED_KARMA)
	Sound.play("gust", Run.P.position, 0, 1.6)
	People.add("corin", "nest_scared")
	_corin(NestWords.R_SCARED)
	Save.save()
## (Chick) She is in the middle of this, or it is over for her: she isn't anywhere else.
static func has_bird() -> bool: return Storm.has_bird() or on() and not w.trap.is_empty() and w.trap.step not in ["put", "back"]


# ---------------------------------------------------------------- who says what

static func home(id: String) -> Variant:
	if id == "hesper" and on() and not w.trap.is_empty(): return sq(NestData.HESPER_AWAY)      # (with her baskets, and her back to it)
	if id != "corin" or not on(): return null
	if not w.trap.is_empty():
		if w.trap.step == "net" and w.trap.t > 1.0: return w.trap.coin + Vector2(-54, 6)
		return sq(NestData.HIDES)
	var d := _d()
	# he doesn't come and go while you can see him: there is a village of bridges between his house and this
	if d.ivo != "" and d.spoke != (d.chain if d.chain != "" else "-"): w.stays = true
	elif Run.P != null and Run.P.position.distance_to(sq(NestData.CORIN)) > 1100: w.stays = false
	return sq(NestData.CORIN) if w.get("stays", false) else null
static func hurry(id: String) -> bool: return id in ["corin", "hesper"] and on() and not w.trap.is_empty()


static func _then(n: Dictionary, s: String, options: Array, reopen: Callable) -> void:
	Run.dialog_next = Quests._say(n, T(s), options)
	reopen.call()


## The chain itself, looked at.
static func chain_talk(close: Callable, reopen: Callable) -> Dictionary:
	var W := NestWords
	var d := _d()
	var n := {"name": W.C_NAME, "role": "", "c": "#9aa4ae", "portrait": "pipe_collar"}
	var plan := func(p: String) -> void:
		d.plan = p
		d.looked = true
		w.k = 0.0
		_iron()
		Save.save()
		close.call()
	var opens := {"label": T(W.C_LOOSE), "fn": func():
		if not Save.d.seals.has("gales"): return plan.call("loose")
		var ask := [{"label": T(W.C_WARN_YES), "fn": func(): plan.call("loose")}]
		if Storm.state() == "": ask.push_front({"label": T(StormWords.CHAIN_WAIT), "fn": func():
			d.looked = true
			Storm.begin()
			close.call()})
		_then(n, W.C_WARN, ask + [{"label": T(W.C_LATER), "fn": close}], reopen)}
	var out := [opens]
	if d.chain == "": out.append({"label": T(W.C_NAIL), "fn": func(): plan.call("nail")})
	out.append({"label": T(W.C_LATER), "fn": func():
		d.looked = true
		close.call()})
	return Quests._say(n, T(W.C_TEXT_NAILED if d.chain == "nailed" else W.C_TEXT_ON if d.get("looked", false) else W.C_TEXT), out)


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if id == "nest:chain": return chain_talk(close, reopen)
	if id != "corin" or not on(): return {}
	var W := NestWords
	var d := _d()
	var bye := {"label": T(W.BYE), "fn": close}
	if d.ivo == "": return {}
	if d.chain == "sold":
		if d.spoke != "sold":
			d.spoke = "sold"
			Run.toast(T(W.PAID_SOLD), Color(PurseData.COIN))
			return Quests._say(n, T(W.R_SOLD), [bye])
		if not d.knot and days() >= 1:
			d.knot = true
			return Quests._say(n, T(W.R_KNOT), [{"label": T(W.BYE), "fn": func():
				close.call()
				Artifacts.give("knot")}])
		return {}
	if d.chain == "loose":
		if d.spoke == "loose": return {}
		d.spoke = "loose"
		return Quests._say(n, T(W.R_LOOSE), [bye])
	if d.chain == "nailed":
		if d.dined: return {}
		d.spoke = "nailed"
		return Quests._say(n, T(W.R_NAILED), [{"label": T(W.Q_EAT), "fn": func():
			close.call()
			_dine()}, {"label": T(W.Q_NOTYET), "fn": close}])
	if not w.trap.is_empty():
		return Quests._say(n, T(W.R_YES2), [{"label": T(W.Q_BACK), "fn": func():
			d.corin = "no"
			w.trap = {}
			Save.save()
			_then(n, W.R_NO, [bye], reopen)}, bye]) if w.trap.step in ["put", "back"] else {}
	match d.corin:
		"":
			return Quests._say(n, T(W.R_WAIT), [{"label": T(W.Q_CRACK), "fn": func():
				d.corin = "met"
				People.add("corin", "nest")
				_ask(n, close, reopen)}, bye])
		"met": return _offer(n, W.R_ASK if Chick.friend() else W.R_NOBIRD, close, reopen)
		"asked": return _offer(n, W.R_AGAIN, close, reopen)
	return {}


static func _ask(n: Dictionary, close: Callable, reopen: Callable) -> void:
	Run.dialog_next = _offer(n, NestWords.R_ASK if Chick.friend() else NestWords.R_NOBIRD, close, reopen)
	reopen.call()


static func _offer(n: Dictionary, s: String, close: Callable, reopen: Callable) -> Dictionary:
	var W := NestWords
	var d := _d()
	if not Chick.friend(): return Quests._say(n, T(s), [{"label": T(W.BYE), "fn": close}])
	d.corin = "asked"
	return Quests._say(n, T(s), [
		{"label": T(W.Q_NO), "fn": func():
			d.corin = "no"
			d.spoke = "-"
			Save.save()
			_then(n, W.R_NO, [{"label": T(W.BYE), "fn": close}], reopen)},
		{"label": T(W.Q_YES), "fn": func():
			d.corin = "yes"
			d.plan = ""
			_no_iron()
			w.trap = {"step": "put", "t": 0.0}
			Save.save()
			_then(n, W.R_YES, [{"label": T(W.BYE), "fn": close}], reopen)},
		{"label": T(W.Q_THINK), "fn": close}])


static func _dine() -> void:
	_d().dined = true
	Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + NestData.DINNER)
	Run.P.hp = Run.P.max
	Run.P.mana = Run.P.max_mana
	Artifacts.rest()
	Run.fade = 2.4
	w.world.enter_zone(NestData.ZONE, sq(KiteData.POT) + Vector2(0, 60))
	Run.toast(T(NestWords.DINNER).format({"m": roundi(Save.d.rested / 60)}), Color("#ffe9a8"))
	Save.save()


## (Calma) What else there is to ask them.
static func asks(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Array:
	if id != "hesper": return []
	var W := NestWords
	var d := _d()
	var bye := [{"label": T(W.BYE), "fn": close}]
	var out := []
	if not d.story and d.ivo == "" and (d.seen or d.get("hint", false)):
		out.append({"label": T(W.Q_BASKETS), "fn": func(): _then(n, W.H_ONE, [{"label": T(W.Q_GO), "fn": func(): _then(n, W.H_TWO, [{"label": T(W.Q_GO), "fn": func():
			d.story = true
			d.basket = "got"
			begin()
			People.add("hesper", "nest")
			Run.toast(T(W.BASKET), Color("#ffe9a8"))
			Save.save()
			_then(n, W.H_THREE, bye, reopen)}], reopen)}], reopen)})
	var give := func(how: String, s: String) -> void:
		d.told = how
		d.told_at = Save.d.played
		if how == "lie": Karma.shift(NestData.LIE_KARMA)
		elif how == "late": Karma.shift(NestData.LATE_KARMA)
		People.add("hesper", "nest_" + how)
		_check()
		Save.save()
		_then(n, s, bye, reopen)
	if d.ivo == "open" and d.told == "":
		out.append({"label": T(W.Q_BEEN), "fn": func(): _then(n, W.H_BEEN, [
			{"label": T(W.Q_TRUTH), "fn": func(): give.call("truth", W.H_TRUTH if d.story else W.H_TRUTH_NEW)},
			{"label": T(W.Q_LIE), "fn": func(): give.call("lie", W.H_LIE)}, {"label": T(W.Q_NOTYET), "fn": close}], reopen)})
	elif d.told == "lie": out.append({"label": T(W.Q_LATE), "fn": func(): give.call("late", W.H_LATE)})
	return out


## (Calma) What they say now, before what they always say: [] if nothing has changed for them.
static func says(id: String) -> Array:
	if not _is(): return []
	var W := NestWords
	var d := _d()
	var c := chain()
	if id == "hesper":
		if d.basket == "got" and d.ivo == "": return W.H_WAITS
		if d.told == "lie" and c != "sold": return W.H_LIED
		if told() and c == "": return W.H_TOLD
	if c == "" or c == "sold" and days() < 1 and id in W.NOT_YET: return []
	return W.AFTER[c].get(id, [])


# ---------------------------------------------------------------- from the test panel

static func rehearse(world: GameWorld, what: String) -> void:
	for q in [NestData.QUEST, KiteData.QUEST, ChickData.QUEST]: Save.d.quests.erase(q)
	for k in ["nest", "kite", "calma", "chick"]: Save.d.erase(k)
	Save.d.seals.erase("gales")
	Kite._d().state = "done"
	Save.d.quests[KiteData.QUEST] = {"state": "done", "n": 0}
	Chick._d().merge({"state": "done", "name": "Vela", "trust": ChickData.TRUST, "set": [true, true, true, true, true], "well": [true, true, true, true, true]}, true)
	Save.d.quests[ChickData.QUEST] = {"state": "done", "n": 0}
	if Purse.coins() < 5: Purse._d().coins = 5
	Run.boss_down.erase(NestData.WHO)
	var d := _d()
	var at := [60.0, 26.6]
	if what in ["hesper", "door"]:
		d.seen = true
		at = [67.1, 60.3] if what == "hesper" else [31.0, 27.6]
	else:
		d.story = true
		d.basket = "got"
		d.state = "on"
		Save.d.quests[NestData.QUEST] = {"state": "active", "n": 0}
	if what in ["hand", "chain", "tell", "corin", "trap", "nailed", "loose", "sold", "still"]:
		d.merge({"ivo": "open", "basket": "left", "bat": [2830.0, 960.0], "at": [2976.0, 800.0], "face": 0.4}, true)
		at = [62.4, 20.4]
		if what == "hand": d.ivo = "fell"
	if what == "tell": at = [67.1, 60.3]
	if what in ["corin", "trap"]: at = [65.6, 57.4]
	if what == "trap": d.corin = "yes"
	if what in ["nailed", "loose", "sold", "still"]:
		d.merge({"chain": "sold" if what == "still" else what, "when": Save.d.played - (KarmaData.DAY * 2.2 if what == "still" else 0.0), "told": "truth", "told_at": -9999.0, "spoke": "x"}, true)
		if d.chain == "sold": Save.d.chick.lost = true
		_check()
		at = [65.6, 57.4] if what != "still" else [62.4, 20.4]
	world.enter_zone(NestData.ZONE, sq(at))


# ---------------------------------------------------------------- words

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if not on() or get_parent() != Run.zone or Run.quiet or Run.P == null: return
	var p := Run.P.position
	if w.say != "":
		TroubleLayer.bubble_on(self, p + Vector2(0, -40), w.say, minf(1, w.say_t * 5))
		# what was in his hand, from close up
		if w.say == T(NestWords.HAND):
			var k := minf(1, w.say_t * 3)
			draw_circle(p + Vector2(0, 92), 46 * k, Color(1, .93, .75, .16 * k), true, -1, true)
			AshArt.put(self, "crag/ringclose", p + Vector2(0, 92), .25, 1.7 * k, Color(1, 1, 1, k))
	elif Run.talk_to.begins_with("nest:"): Look.wtext(self, Look.BODY, 14, T(prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), p + Vector2(0, 54), Color("#ffd76a"))
	if not w.trap.is_empty() and w.trap.step == "back": Look.wtext(self, Look.BODY, 15, T(NestWords.STEP_BACK), p + Vector2(0, 78), Color("#fff3c4"))
	if w.work or w.k > 0 and _d().plan != "":
		var at := sq(NestData.ANCHOR if _d().plan == "loose" else NestData.CRACK) + Vector2(0, 46)
		draw_rect(Rect2(at + Vector2(-52, 0), Vector2(104, 9)), Color("#1a1410", .85))
		draw_rect(Rect2(at + Vector2(-50, 2), Vector2(100 * minf(1, w.k), 5)), Color("#e8c078"))
		if w.work and _d().plan == "loose" and Peaks.gust(sq(NestData.ANCHOR))[0] != "": Look.wtext(self, Look.BODY_BOLD, 15, T(NestWords.HOLD_ON), at + Vector2(0, 32), Color("#ffb09a"))

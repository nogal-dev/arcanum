class_name Porter
extends Node2D
## "The door from inside" (v0.138; places and numbers in PorterData, words in PorterWords, who says what in PorterTalk, drawing in PorterArt): the
## Guardian before the Ember Forge, that Aldous made and never told until when; the wheel in the Forge's last hall that shuts the valley's door; the
## drain, dug by day if it wasn't on the great night; and the valley with its river gone out, and the tunnel the first flow left.
##
## Save.d.porter: state "" / "asked" / "done"; how "" / "kneels" / "broken", at: where it fell; piece "" / "got" / "given"; told: he has said where the
## wheel is; tried: it pushed back; dig "" / "on" / "done", k: how far; turns; shut; heard: who has spoken of it.

## {world, zone, foe, kneel, walk, open, crew, dig, foes, wheel...}
static var w := {}
static var live: Porter = null
static var _full = null
var _say := {}
var _over: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * PorterData.T
static func _is() -> bool: return Save.d.get("porter") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("porter")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.porter = {}
	Save.d.porter.merge({"state": "", "how": "", "at": [], "piece": "", "told": false, "tried": false, "dig": "", "k": 0.0, "turns": 0, "shut": false, "heard": []})
	_full = Save.d.porter
	return Save.d.porter
static func _of(k: String, none: Variant) -> Variant: return Save.d.porter.get(k, none) if _is() else none
static func state() -> String: return _of("state", "")
static func how() -> String: return _of("how", "")
static func cold() -> bool: return _of("shut", false)
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func above() -> bool: return on() and w.zone.id == PorterData.ZONE
static func inside() -> bool: return on() and w.zone.id == PorterData.ROOM
static func below() -> bool: return on() and w.zone.id == PorterData.TUBE
static func is_it(e: Enemy) -> bool: return e.def.id == PorterData.WHO
## He goes up with you, and says when it is enough.
static func comes() -> bool: return state() == "asked" and how() == "" and Smoke.out() and not Spill.deal()
static func drained() -> bool: return Spill._of("drained", false)
static func wants_piece() -> bool: return state() == "asked" and how() == "broken" and not Smoke.out()
static func crew() -> Array: return PorterData.CREW.filter(func(id): return not Spill.dead(id) and (id != "bryn" or Spill.helps()))


# ---------------------------------------------------------------- laying it out

## Before the zone is built: with the door shut there is no lava left to fall into.
static func on_map(m: Dictionary) -> void:
	if String(m.get("name", "")) != PorterData.ZONE or not cold(): return
	for k in [["circles", 3], ["rects", 4], ["turned", 5], ["tris", 6]]:
		if m.has(k[0]): m[k[0]] = m[k[0]].filter(func(o): return o.size() <= k[1] or int(o[k[1]]) != Zone.LAVA)


static func pack(zone_id: String, n: int) -> int: return floori(n / 2.0) if zone_id == PorterData.ZONE and cold() else n
## (Creatures) It is no longer there to be fought.
static func gone(type: String) -> bool: return type == PorterData.WHO and how() != ""


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	live = null
	# (guardians that are gone for good count for whoever asks for them later)
	var over := {PorterData.WHO: how() != "", WitchData.WHO: Witch.gone(WitchData.ZONE), "colossus": Colossus.state() == "done", NestData.WHO: Nest.gone(NestData.WHO)}
	for q in WorldData.QUESTS:
		for who in over: if over[who] and q.goal.kind == "boss" and Save.d.quests.get(q.id, {}).get("state", "") == "active" and not Save.d.quests[q.id].get("got", []).has(who): Quests.count(q, who)
	if not zone.id in [PorterData.ZONE, PorterData.ROOM, PorterData.TUBE]: return
	if zone.id == PorterData.ZONE and not zone.map.has("ash"): return
	w = {"world": world, "zone": zone, "kneel": {}, "open": .35, "want": .35, "crew": [], "dig": {}, "work": false, "k": 0.0, "clacks": 0, "foes": false, "far": 0.0, "told": {}, "knock": 0, "i": 0, "scene": [], "stands": []}
	if zone.id == PorterData.ZONE:
		match how():
			"kneels": Deep._disc(zone, sq(PorterData.ASIDE), 34, Zone.L_WALK)
		if cold(): for q in [PorterData.EAST, PorterData.WEST]: Deep._disc(zone, sq(q) + Vector2(0, -10), 26, Zone.L_WALK)
		if _of("dig", "") == "on": _crew()
	elif zone.id == PorterData.ROOM: Deep._disc(zone, sq(PorterData.WHEEL), 28, Zone.L_WALK)
	live = Porter.new()
	live.name = "Porter"
	zone.add_child(live)
	zone.add_child(PorterArt.new())


func _ready() -> void:
	z_index = 9
	visibility_layer = GameWorld.LABELS


# ---------------------------------------------------------------- the Guardian

## (Combat) With him behind you, it isn't you who finishes it.
static func spared(e: Enemy) -> void:
	if not above() or not is_it(e) or not comes(): return
	if e.hp > e.max * PorterData.KNEELS: return
	e.hp = maxf(1, e.max * PorterData.KNEELS * .5)
	if not w.kneel.is_empty(): return
	e.yielded = "kneels"
	e.aggro = false
	e.kx = 0
	e.ky = 0
	w.kneel = {"e": e, "t": 0.0, "step": 0}
	var from: Vector2 = Run.people.aldous.at
	if from.distance_to(e.position) > 800: Run.people.aldous.at = e.position + (sq(PorterData.WAITS) - e.position).normalized() * 420      # (you had left him behind)
	Sound.play("hit_steel", e.position, 3, .6)
	Run.shake = maxf(Run.shake, .6)
	Run.toast(T(PorterWords.KNEELS), Color("#ffd9a8"))
	_calls(PorterWords.C_STOP)


## (Creatures) It doesn't go beyond what it guards; and on its knees it does nothing.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if not is_it(e) or not above(): return false
	if e.yielded != "":
		e.move(dt, Vector2.ZERO, zone)
		return true
	var home := sq(PorterData.POST)
	if Run.P.position.distance_to(home) <= PorterData.LEASH and Run.P.hp > 0:
		w.far = 0.0
		if e.aggro and comes() and not w.told.has("stay"):
			w.told.stay = true
			_calls(PorterWords.C_STAY)
		return false
	if e.aggro:
		e.aggro = false
		if e.hp < e.max: Run.toast(T(PorterWords.LETS_BE), Color("#c9b9a4"))
	w.far += dt
	var to := home - e.position
	e.move(dt, to.normalized() * e.sp * 1.4 if to.length() > 10 else Vector2.ZERO, zone)
	if to.length() <= 60 and e.hp < e.max: e.hp = minf(e.max, e.hp + e.max * PorterData.MENDS * dt)
	return true


## (Combat) It has been broken.
static func fell(e: Enemy) -> void:
	if not is_it(e) or how() != "" or Save.d.zone != PorterData.ZONE: return
	var d := _d()
	d.how = "broken"
	d.at = [e.position.x, e.position.y]
	Run.shake = maxf(Run.shake, .8)
	Sound.play("hit_steel", e.position, 5, .45)
	Save.save()


static func _calls(s: String) -> void:
	var at: Vector2 = Run.people.aldous.at if Run.people.has("aldous") else sq(PorterData.WAITS)
	Run.calls = Run.calls.filter(func(c): return c.at.distance_to(at) > 900 or c.t < 0)      # (one thing at a time, and the last)
	Run.call_out(T(Quests._npc("aldous").name), T(s), at, Color("#e8dcc0"))


## He comes to it with that walk of his, puts a hand on it, and tells it what he never told it.
static func _hand(dt: float) -> void:
	var k: Dictionary = w.kneel
	k.t += dt
	match k.step:
		0:
			if Run.people.aldous.at.distance_to(_beside()) < 14 or k.t > 11: _step(PorterWords.C_ME)
		1: if k.t > 3.4: _step(PorterWords.C_DONE)
		2:
			if k.t < PorterData.RISES: return
			var e: Enemy = k.e
			k.p = e.position
			var d := _d()
			d.how = "kneels"
			e.no_death = true
			Combat.enemy_died(e)
			Run.E.erase(e)
			e.queue_free()
			k.step = 3
			k.t = 0.0
			w.want = 1.0
			Sound.play("groan", k.p, 0, .7)
			Save.save()
		3:
			var to := sq(PorterData.ASIDE)
			k.p = k.p.move_toward(to, PorterData.WALK * dt)
			if fmod(k.t, .8) < dt: Sound.play("hit_steel", k.p, -8, .5)
			if k.p.distance_to(to) > 1: return
			_step(PorterWords.C_AFTER)
			Deep._disc(w.zone, to, 34, Zone.L_WALK)
			Run.toast(T(PorterWords.STANDS), Color("#ffd76a"))
			w.kneel = {}
static func _step(s: String) -> void:
	w.kneel.step += 1
	w.kneel.t = 0.0
	_calls(s)
static func _beside() -> Vector2:
	var p: Vector2 = w.kneel.e.position if w.kneel.step < 3 and is_instance_valid(w.kneel.e) else w.kneel.p
	return p + Vector2(-58, 14)


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or Grip.busy() or Run.fight > 0: return ""
	var D := PorterData
	if inside(): return "porter:wheel" if not cold() and Save.d.seals.has("embers") and p.distance_to(sq(D.WHEEL)) < 88 and not Run.E.any(func(e): return e.tier == "boss" and e.hp > 0) else ""
	if below():
		if p.distance_to(sq(D.UP_W)) < 80: return "porter:up:w"
		if p.distance_to(sq(D.UP_E)) < 80: return "porter:up:e"
		for k in D.LOOKS: if p.distance_to(sq(D.LOOKS[k])) < D.BY: return "porter:see:" + k
		return ""
	if how() == "broken" and p.distance_to(scrap()) < D.SCRAP_BY: return "porter:piece" if wants_piece() and _d().piece == "" else "porter:scrap"
	if how() == "kneels" and w.kneel.is_empty() and p.distance_to(sq(D.ASIDE)) < 84: return "porter:knock"
	if _of("dig", "") == "on" and not w.work and p.distance_to(sq(D.LEVER)) < 78: return "porter:lever"
	if cold():
		if p.distance_to(sq(D.EAST)) < D.MOUTH_BY: return "porter:down:e"
		if p.distance_to(sq(D.WEST)) < D.MOUTH_BY: return "porter:down:w"
		if p.distance_to(sq(D.HOUSE_LOOK)) < 80: return "porter:house"
	return ""


static func prompt(what: String) -> String:
	match what:
		"porter:wheel": return PorterWords.P_WHEEL
		"porter:piece": return PorterWords.P_SCRAP
		"porter:knock": return PorterWords.P_KNOCK
		"porter:lever": return PorterWords.P_LEVER
		"porter:down:e", "porter:down:w": return PorterWords.P_DOWN
		"porter:up:e", "porter:up:w": return PorterWords.P_UP
	return PorterWords.P_LOOK


static func scrap() -> Vector2: return Vector2(_d().at[0], _d().at[1]) if _d().at.size() == 2 else sq(PorterData.POST)


static func use(what: String) -> void:
	if not on(): return
	var d := _d()
	match what:
		"porter:wheel", "porter:lever":
			w.work = true
			w.from = Run.P.position
			Sound.play("creak", Run.P.position, 0, .6)
		"porter:piece":
			d.piece = "got"
			Sound.play("hit_steel", scrap(), -6, 1.3)
			live.say(PorterWords.PIECE)
			Save.save()
		"porter:scrap": live.say(PorterWords.LOOK_SCRAP)
		"porter:house": live.say(PorterWords.LOOK_HOUSE)
		"porter:knock":
			live.say(PorterWords.KNOCKS[w.knock % PorterWords.KNOCKS.size()])
			w.knock += 1
			w.want = 1.0 if w.want < .9 else .35
			Sound.play("hit_steel", sq(PorterData.ASIDE), -4, .8)
		"porter:down:e", "porter:down:w":
			Sound.play("whoosh", Run.P.position, -6, .7)
			w.world.enter_zone(PorterData.TUBE, sq(PorterData.TUBE_IN[what.right(1)]))
		"porter:up:e", "porter:up:w":
			var q: Array = PorterData.EAST if what.ends_with("e") else PorterData.WEST
			w.world.enter_zone(PorterData.ZONE, sq(q) + Vector2(0, 62))
		_: live.say(PorterWords.LOOKS[what.get_slice(":", 2)])


## As long as you hold it, and stay by it.
static func _holds() -> bool:
	if w.work and (not Input.is_action_pressed("interact") or Run.P.position.distance_to(w.from) > 36 or Run.P.hp <= 0): w.work = false
	return w.work


# ---------------------------------------------------------------- the wheel

static func _wheel(dt: float) -> void:
	var d := _d()
	if cold(): return
	var P := PorterData
	var at := sq(P.WHEEL)
	if not _holds():
		if w.k > 0:
			if w.k > .3 and not w.told.has("slip"):
				w.told.slip = true
				Run.toast(T(PorterWords.SLIPPED), Color("#c99a66"))
			w.k = maxf(0, w.k - dt / P.SECS * P.SLIPS)
			if fmod(Run.time, .14) < dt: Sound.play("latch", at, -8, 1.2)
		return
	w.k += dt / P.SECS
	if fmod(Run.time, .5) < dt: Sound.play("creak", at, -1, .55 + .3 * w.k)
	Run.shake = maxf(Run.shake, .06)
	if not drained():
		if w.k < P.GIVES: return
		w.work = false
		Run.shake = maxf(Run.shake, .9)
		Sound.play("groan", at, 3, .5)
		Run.toast(T(PorterWords.BLOCKED_DEAL if Spill.deal() else PorterWords.BLOCKED), Color("#ff9a6a"))
		if d.tried: return
		d.tried = true
		if state() == "" and not Spill.deal(): begin()
		Save.save()
		return
	if w.k < 1: return
	w.k = 0.0
	d.turns += 1
	Run.shake = maxf(Run.shake, .5)
	Sound.play("hit_steel", at, 3, .5)
	if d.turns < P.TURNS:
		Run.txt(at.x, at.y - 46, T(PorterWords.CLACK[d.turns - 1]), Color("#ffd9a8"), true)
		if d.turns == P.FOES_AT and not w.foes:
			w.foes = true
			w.work = false
			for i in P.FOES.size():
				var e := Enemy.make(P.FOES[i], sq(P.FOES_FROM[i]), 7, "normal")
				e.aggro = true
				w.world.add_creature(e)
				Run.ring(e.x, e.y, 40, Color("#ff7a3a"), .5)
			Sound.play("hit_fire", sq(P.FOES_FROM[1]))
		Save.save()
		return
	_shuts()


static func _shuts() -> void:
	var d := _d()
	d.shut = true
	w.work = false
	if state() == "": begin()
	if Herd.state() in ["", "asked"]:      # (with the ring gone black, they walked off that rock by themselves)
		Herd._d().merge({"state": "done", "end": "walked", "out": [0, 1, 2, 3, 4, 5]}, true)
		if Save.d.quests.has(HerdData.QUEST): Save.d.quests[HerdData.QUEST].state = "done"
	Run.shake = 1.4
	Sound.play("grille", sq(PorterData.WHEEL), 5, .5)
	Run.after(1.0, func(): Sound.play("hit_earth", Run.P.position, 4, .35))
	Run.after(1.4, func(): Run.toast(T(PorterWords.SHUT), Color("#cfe8b0")))
	if state() != "done": Commission.ready(PorterData.QUEST)
	Save.save()


# ---------------------------------------------------------------- the drain, by day

static func dig() -> void:
	_d().dig = "on"
	Save.save()
	if above(): _crew()


static func _crew() -> void:
	if not w.dig.is_empty(): return
	for id in crew():
		var p := sq(SpillData.DIG[id])
		var m := Mates.add(w.world, Mate.make(id, p, Mate.pic(id, ""), 5))
		m.busy = true
		m.home = p
		m.brave = SpillData.BRAVE[id]
		w.crew.append(m)
	w.dig = {"k": _d().k, "cool": 4.0}
	w.next = 12.0
	Spill.w.dig = w.dig      # (the stone is the same one, and SpillArt draws it)
	var e := Spire._stand_in(w.world, sq(SpillData.ROCK), SpillData.ROCK_R, "porter-rock")
	w.stands.append(e)


static func is_stand_in(e: Enemy) -> bool: return e.trouble == "porter-rock"
static func hit(_e: Enemy, el: String, form: String) -> void:
	if w.dig.is_empty() or w.dig.k >= 1 or not SpillData.COOL_HIT.has(el): return
	w.dig.cool = minf(SpillData.COOL_MOST, w.dig.cool + SpillData.COOL_HIT[el] * (.3 if form in SpireData.HELD_FORMS else 1.0))


static func _digs(dt: float) -> void:
	var D: Dictionary = w.dig
	var P := PorterData
	Spill.w.t = float(Spill.w.t)
	for m: Mate in w.crew: if is_instance_valid(m) and Run.people.has(m.id): Run.people[m.id].at = m.position
	if D.k >= 1: return
	var rock := sq(SpillData.ROCK)
	if Run.P.position.distance_to(rock) > 640: return
	if not w.told.has("begin"):
		w.told.begin = true
		if D.k <= 0: w.scene = PorterWords.D_BEGINS.duplicate()
	D.cool = maxf(4, D.cool - dt)      # (warm, not red: she's low)
	var n := 0.0
	for m: Mate in w.crew:
		m.home = sq(SpillData.DIG[m.id])
		var busy := Spill.digging(m)
		m.busy = busy
		if not busy:
			if not m.mind in ["down", "gone"]: m.still_as = ""
			continue
		n += 1
		m.look = lerp_angle(m.look, (rock - m.position).angle(), .2)
		m.still_as = "bar" + ("1" if fmod(Run.time + hash(m.id) % 10 * .1, 1.3) < .8 else "2")
	if _holds(): n += P.YOU
	if n > 0 and fmod(Run.time, .65) < dt: Sound.play("hit_steel", rock, -10, randf_range(.8, 1.1))
	D.k += n * (P.COOLED if D.cool > 4 else 1.0) / P.DIG_SECS * dt
	_d().k = D.k
	w.next -= dt
	if w.next <= 0 and D.k < .9:
		w.next = P.FOES_EVERY
		var first: bool = not w.told.has("foes")
		w.told.foes = true
		if first: Run.toast(T(PorterWords.D_FOES), Color("#ff9a7a"))
		for i in 3:
			var e := Enemy.make(["imp", "imp", "devil"][i], sq(SpillData.FOES_FROM) + Vector2.from_angle(TAU * i / 3) * 34, 5, "normal")
			e.aggro = true
			w.world.add_creature(e)
	w.bark = float(w.get("bark", 6.0)) - dt
	if not w.scene.is_empty() or w.bark <= 0:
		if w.bark <= 0 or w.get("spoke", 0.0) < Run.time - 2.8:
			w.spoke = Run.time
			w.bark = randf_range(5, 8)
			var says: Array = w.scene.pop_front() if not w.scene.is_empty() else []
			w.i += 1
			var up: Array = w.crew.filter(func(m): return m.standing())
			if says.is_empty() and not up.is_empty():
				var m: Mate = up[w.i % up.size()]
				m.say(PorterWords.D_SAY[m.id][w.i % PorterWords.D_SAY[m.id].size()])
			elif not says.is_empty(): for m in up: if m.id == says[0]: m.say(says[1])
	if D.k < 1: return
	_d().dig = "done"
	Spill._d().drained = true
	w.work = false
	Run.shake = 1.0
	Sound.play("hit_earth", rock, 6, .4)
	Run.toast(T(PorterWords.D_OPEN), Color("#ffd9a8"))
	for m: Mate in w.crew: m.still_as = ""
	for i in PorterWords.D_LAST.size():
		var says: Array = PorterWords.D_LAST[i]
		Run.after(1.5 + 3 * i, func(): for m in w.get("crew", []): if is_instance_valid(m) and m.id == says[0]: m.say(says[1]))
	for id in crew(): People.add(id, "wheel_dug")
	Save.save()


static func mate(id: String) -> Mate: return Mates.by(id) if above() and not w.dig.is_empty() else null


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.open = move_toward(w.open, w.want, dt * .9)
	if inside(): return _wheel(dt)
	if not above(): return
	if not w.kneel.is_empty(): _hand(dt)
	# (nobody sees him cover all that ground)
	var h = home("aldous")
	if h != null and Run.people.has("aldous") and w.kneel.is_empty():
		var q: Vector2 = Run.people.aldous.at
		if not w.has("placed") or q.distance_to(h) > 400 and q.distance_to(Run.P.position) > 900 and h.distance_to(Run.P.position) > 640: Run.people.aldous.at = h
	w.placed = true
	if not w.dig.is_empty(): _digs(dt)
	if how() == "kneels" and w.kneel.is_empty():
		# what comes near its door is put back where it was; and for you it opens its arms
		var door := sq(PorterData.ASIDE)
		w.want = 1.0 if Run.P.position.distance_to(door) < 300 else .35
		for e in Run.enemies_near(door.x, door.y, PorterData.KEEPS):
			if e.trouble != "" or e.hp <= 0 or Run.time - float(e.get_meta("porter", -9.0)) < 2.2: continue
			e.set_meta("porter", Run.time)
			var u: Vector2 = (e.position - door).normalized()
			Combat.shove(e, u.x * 520, u.y * 520)
			w.swing = Run.time
			Sound.play("hit_steel", door, -4, .7)


## Where he is, if it has to do with this.
static func home(id: String) -> Variant:
	if id != "aldous" or not above() or not Smoke.out() or Spill.deal() or not Spill.over(): return null
	if not w.kneel.is_empty(): return _beside()
	if comes(): return sq(PorterData.WAITS)
	if how() == "kneels": return sq(PorterData.BY_IT)
	return scrap() + Vector2(-64, 26) if how() == "broken" and state() != "done" else null


static func begin() -> void:
	_d().state = "asked"
	Commission.start(PorterData.QUEST)
	People.add("aldous", "wheel")
	Save.save()


static func finish() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[PorterData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != PorterData.QUEST)
	Rules.gain_char_xp(PorterData.XP)
	Run.toast(T(PorterWords.DONE), Color("#ffd76a"))
	People.add("aldous", "wheel_" + ("kneels" if d.how == "kneels" else "broken"))
	Karma.word(PorterData.ZONE, "good", 4.0)
	Sound.play("learn")
	Save.save()


static func now() -> String:
	var S := PorterWords.STEPS
	var d := _d()
	if d.shut: return T(S.tell)
	if d.how == "": return T(S.him if Smoke.out() else S.him_in)
	if wants_piece() and d.piece != "given": return T(S.piece if d.piece == "got" else S.take)
	if d.dig == "on": return T(S.dig).format({"n": roundi(d.k * 100)})
	if d.tried: return T(S.again if drained() else S.blocked)
	return T(S.wheel)


static func lights() -> Array:
	var P: Vector2 = Run.P.position
	var out := [[P, P, 330.0, -1.0]]
	for q in [PorterData.UP_W, PorterData.UP_E]: out.append([sq(q), sq(q), 260.0, .9])
	var leaf := sq(PorterData.LOOKS.leaf)
	out.append([leaf, leaf, 170.0, .7])
	return out + Hearth.lights()


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(PorterData.QUEST)
	Run.boss_down.erase(PorterData.WHO)
	Spill.rehearse(world, "table" if not what in ["blocked", "dig"] else "camp")
	Spill._next = ""
	Save.d.spill.state = "done"
	Save.d.quests[SpillData.QUEST].state = "done"
	Save.d.porter = {}
	var d := _d()
	Smoke._d().out = what != "alone"
	if not what in ["with"]: begin()
	var fit := "kneels"
	match what:
		"alone", "with": fit = ""
		"sits":
			fit = "broken"
			d.at = [PorterData.POST[0] * 48, PorterData.POST[1] * 48]
	d.how = fit
	if not what in ["alone", "with"]: d.told = what != "sits"
	match what:
		"dig": d.merge({"tried": true, "dig": "on"}, true)
		"cold", "tube":
			d.shut = true
			d.turns = PorterData.TURNS
			Save.d.quests[PorterData.QUEST].state = "ready"
	match what:
		"wheel", "blocked":
			if not Save.d.seals.has("embers"): Save.d.seals.append("embers")
			Run.boss_down["forgemother"] = true
			world.enter_zone(PorterData.ROOM, sq([22, 34]))
			for e in Run.E: if e.tier == "boss":
				e.no_death = true
				e.hp = 0
		"dig": world.enter_zone(PorterData.ZONE, sq(SpillData.DRAIN_YOU))
		"tube": world.enter_zone(PorterData.TUBE, sq(PorterData.TUBE_IN.w))
		"cold": world.enter_zone(PorterData.ZONE, sq([207, 74]))
		"with", "sits": world.enter_zone(PorterData.ZONE, sq([SmokeData.UP[0], SmokeData.UP[1]] if what == "with" else [205, 80]))
		_: world.enter_zone(PorterData.ZONE, sq([200, 78]))


# ---------------------------------------------------------------- words

func say(s: String) -> void: _say = {"text": s, "t": 0.0}


func _process(dt: float) -> void:
	if not _say.is_empty():
		_say.t += dt
		if _say.t > 5.4: _say = {}
	queue_redraw()


func _draw() -> void:
	if Run.quiet or Run.P == null or get_parent() != Run.zone: return
	if not _say.is_empty(): return TroubleLayer.bubble_on(self, Run.P.position + Vector2(0, -40), tr(_say.text), minf(1, _say.t * 5))
	if Run.talk_to.begins_with("porter:") and not Porter.w.work: Look.wtext(self, Look.BODY, 14, tr(Porter.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))

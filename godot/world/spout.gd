class_name Spout
extends Node2D
## "The big one" (v0.134; places and numbers in SpoutData, words in SpoutWords), and what the springs' mouths do to whoever is by them, before
## and after it: they burn and throw, you and the creatures. The drawing of the jets is Vale's; here, what stops them, the camp's tub, and
## the clock each of them keeps, which goes quicker with each one stopped.
##
## Save.d.spout: state "" / "asked" / "done"; caps: how each of the four was stopped ("" not yet); told: Odger has said what the last one is
## for; end: "hot" (the four) or "whistle" (one left open); bath: when you last used the tub (Save.d.played).

## {zone, clock: a time for each of the map's mouths, k: how much of each of the four is stopped, el, ice: seconds of frost left, hit, ents, stones, great}
static var w := {}
static var _full = null

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SpoutData.T
static func _d() -> Dictionary:
	var d = Save.d.get("spout")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.spout = {}
	Save.d.spout.merge({"state": "", "caps": ["", "", "", ""], "told": false, "end": "", "bath": -1e9})
	_full = Save.d.spout
	return Save.d.spout
static func state() -> String: return Save.d.spout.get("state", "") if Save.d.get("spout") is Dictionary else ""
static func end() -> String: return Save.d.spout.get("end", "") if Save.d.get("spout") is Dictionary else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func capped() -> int: return _d().caps.filter(func(c): return c != "").size() if on() else 0
static func vent(i: int) -> Vector2: return Vector2(w.zone.map.ash.vents[i][0], w.zone.map.ash.vents[i][1])
static func mouth(i: int) -> Vector2: return vent(SpoutData.MOUTHS[i])
static func wide(i: int) -> float: return w.zone.map.ash.vents[i][2] * SpoutData.T


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != SpoutData.ZONE or not zone.map.has("ash"): return
	w = {"world": world, "zone": zone, "clock": [], "k": [0.0, 0.0, 0.0, 0.0], "el": ["", "", "", ""], "ice": [0.0, 0.0, 0.0, 0.0], "hit": {}, "ents": [], "told": {}, "great": -1.0, "bodies": {}}
	for i in zone.map.ash.vents.size(): w.clock.append(i * 2.7)
	for i in 4: w.ents.append(Spire._stand_in(world, mouth(i), 1.0, "spout-%d" % i) if _d().caps[i] == "" and end() == "" else null)
	var gone: int = _d().caps.filter(func(c): return c == "stone").size()
	for i in range(gone, SpoutData.STONES.size()):
		var k := Grip.add_rock(sq(SpoutData.STONES[i]), SpoutData.STONE_R, 1)
		k.spout = true
	var v := Spout.new()
	v.name = "Spout"
	v.z_index = 1
	zone.add_child(v)


## Where a mouth is in its round (Vale.jet), or 2 if it is stopped, or still.
static func jet(i: int) -> float:
	if not on(): return 2.0
	if i == SpoutData.SHY and AshSecrets.shy(): return AshSecrets.jet()
	if i == SpoutData.GREAT and end() == "": return 2.0 if w.great < 0 else Vale.jet(i, w.clock[i])
	var m: int = SpoutData.MOUTHS.find(i)
	if m >= 0 and (_d().caps[m] != "" or w.ice[m] > 0): return 2.0
	return Vale.jet(i, w.clock[i])
static func quiet(m: int) -> bool:
	var k := jet(SpoutData.MOUTHS[m])
	return k < 0 or k > 1
static func stopped(i: int) -> bool: return on() and i in SpoutData.MOUTHS and (_d().caps[SpoutData.MOUTHS.find(i)] != "" or w.ice[SpoutData.MOUTHS.find(i)] > 0)
## How high, against what the table says.
static func high(i: int) -> float: return .5 if i == SpoutData.GREAT and end() == "whistle" else 1.0


static func update(dt: float) -> void:
	if not on(): return
	var n := capped()
	for i in w.clock.size():
		var fast: float = 1.0 + SpoutData.FASTER * n if i in SpoutData.MOUTHS and end() == "" else 1.0
		w.clock[i] += dt * fast
		var k := jet(i)
		if k >= 0 and k < .85: _throws(i)
		elif w.hit.has(i): w.hit.erase(i)
	for m in 4:
		if w.ice[m] <= 0: continue
		w.ice[m] -= dt
		if w.ice[m] <= 0:
			_say("ice_out", mouth(m), "frost")
			w.clock[SpoutData.MOUTHS[m]] = float(Vale.JETS[SpoutData.MOUTHS[m]][0]) - SpoutData.MOUTHS[m] * 2.7      # (and blows at once)
	# (a stone in your arms, by a mouth: the button puts it in)
	if Grip.carrying() and Grip.held.rock.has("spout"):
		var r: Dictionary = Grip.held.rock
		var m := _by(Run.P.position)
		if m >= 0:
			r.prompt = func() -> String: return SpoutWords.P_CAP if quiet(m) else SpoutWords.P_WAIT
			r.place = func() -> void: _stone(m)
		else:
			r.erase("prompt")
			r.erase("place")
	if w.great >= 0 and w.great < 6: w.great += dt


static func _by(p: Vector2) -> int:
	if end() != "": return -1
	for m in 4: if _d().caps[m] == "" and w.ice[m] <= 0 and p.distance_to(mouth(m)) < wide(SpoutData.MOUTHS[m]) + 62: return m
	return -1


static func _stone(m: int) -> void:
	if not quiet(m): return _say("blows", mouth(m), "water")
	Grip.drop_rock(Grip.held.rock)
	Conjure.eat()
	cap(m, "stone")


## It blows: whoever is by it is burnt and thrown, once each time.
static func _throws(i: int) -> void:
	if not w.hit.has(i): w.hit[i] = []
	var at := vent(i)
	var far := wide(i) * SpoutData.NEAR + (14.0 if i == SpoutData.GREAT else 0.0)
	var P := Run.P
	if P.position.distance_to(at) < far + P.r * .4 and not w.hit[i].has(P) and P.hop.is_empty() and P.hp > 0 and P.storey == 0:
		if i == SpoutData.GREAT:
			w.hit[i].append(P)
			_carry(P, at)
		elif P.iframes <= 0:
			w.hit[i].append(P)
			P.hp = maxf(1, P.hp - P.max * SpoutData.HURTS)
			Run.txt(P.x, P.y - 18, str(roundi(P.max * SpoutData.HURTS)), Color("#ff8080"))
			if i == SmokeData.VENT:      # (this one is at the foot of a wall, and there is only one way to go)
				if Grip.busy(): Grip.let_go()
				P.hop = {"from": P.position, "to": Smoke.sq(SmokeData.LANDS), "t": 0.0, "h": Storeys.height(P)}
				Run.shake = maxf(Run.shake, 5.0)
				Sound.play("hit_water", P.position, 0, .8)
			else: _fly(P, (P.position - at).normalized() if P.position.distance_to(at) > 1 else Vector2.DOWN, SpoutData.THROWS)
	for e in Run.E.duplicate():
		if e.hp <= 0 or e.trouble != "" or w.hit[i].has(e) or e.position.distance_to(at) > far + e.r * .6: continue
		w.hit[i].append(e)
		Combat.deal(e, SpoutData.FOES * (1 + .12 * e.lvl), Color("#e8f6f4"), true)
		var u: Vector2 = (e.position - at).normalized()
		Combat.shove(e, u.x * 620, u.y * 620)


static func _carry(P: Player, _at: Vector2) -> void:
	var u: Vector2 = P.move if P.move.length() > .2 else (P.aim - P.position)
	_fly(P, u.normalized() if u.length() > .01 else Vector2.DOWN, SpoutData.CARRIES)
	Sound.play("burst", P.position, 0, .7)


## Through the air, over whatever there is, to the farthest place that way where you can stand.
static func _fly(P: Player, u: Vector2, squares: float) -> void:
	if Grip.busy(): Grip.let_go()
	for turn in [0.0, .5, -.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4, PI]:
		var d := squares
		while d > .8:
			var to: Vector2 = P.position + u.rotated(turn) * d * SpoutData.T
			if not P.zone.bad_step(to, P.r + 3) and not P.zone.in_lava(to):
				P.hop = {"from": P.position, "to": to, "t": 0.0, "h": Storeys.height(P)}
				Run.shake = maxf(Run.shake, 3.0)
				Sound.play("hit_water", P.position, 0, .8)
				return
			d -= .4


# ---------------------------------------------------------------- stopping them

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("spout-")


static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or end() != "": return
	var m := int(e.trouble.right(1))
	if _d().caps[m] != "": return
	var held: bool = form in SpireData.HELD_FORMS
	var key := "at:%d" % m
	if Run.time - float(w.told.get(key, -9.0)) < (.18 if held else .1): return
	w.told[key] = Run.time
	push(m, el, SpoutData.HELD if held else SpoutData.HIT)


## With the book in your hands, by one of them.
static func answers(_el: String, verb: String) -> int: return _by(Run.P.position) if on() and verb == "create" else -1
static func conjure(el: String, verb: String, m: int) -> void:
	var note := "spout:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	push(m, el, 1.0)


static func push(m: int, el: String, by: float) -> void:
	var p := mouth(m)
	if not el in SpoutData.HOLDS and el != "frost": return _say(el, p, el)
	if not quiet(m):
		w.k[m] = 0.0
		return _say("blows", p, el)
	if w.el[m] != el: w.k[m] = 0.0
	w.el[m] = el
	w.k[m] = minf(1, w.k[m] + by)
	Run.ring(p.x, p.y, 46, Color(MagicData.ELEMENTS[el].c), .35)
	if w.k[m] < 1: return
	w.k[m] = 0.0
	if el == "frost":
		w.ice[m] = SpoutData.ICE
		_say("frost", p, el)
	else: cap(m, el)


static func _say(what: String, p: Vector2, el: String) -> void:
	if Run.time - float(w.told.get(what, -99.0)) < 6: return
	w.told[what] = Run.time
	Run.txt(p.x, p.y - 60, T(SpoutWords.TELL[what]), Color(MagicData.ELEMENTS[el].c), true, 3.2)


static func cap(m: int, how: String) -> void:
	var d := _d()
	if d.state == "": ask()
	d.caps[m] = how
	w.ice[m] = 0.0
	if w.ents[m] != null:
		Run.E.erase(w.ents[m])
		w.ents[m].queue_free()
		w.ents[m] = null
	var p := mouth(m)
	Run.ring(p.x, p.y, 90, Color("#ffd76a"), .6)
	Run.shake = maxf(Run.shake, 3.0)
	Sound.play("hit_earth", p, 2, .6)
	Run.toast(T(SpoutWords.CAPPED[how]), Color("#cfe8b0"))
	var left := 4 - capped()
	if left == 0: return finish("hot")
	Run.toast(T(SpoutWords.LEFT[left]), Color("#ffcf8a"))
	if left == 1 and not d.told: Run.call_out(T(Quests._npc("odger").name), T(SpoutWords.O_WAIT), sq(SpoutData.ODGER), Color("#9ad8d0"))
	Save.save()


static func ask() -> void:
	_d().state = "asked"
	Commission.start(SpoutData.QUEST)
	People.add("odger", "spout")


static func finish(how: String) -> void:
	var d := _d()
	d.end = how
	d.state = "done"
	for m in 4:
		if w.ents[m] == null: continue
		Run.E.erase(w.ents[m])
		w.ents[m].queue_free()
		w.ents[m] = null
	w.great = 0.0
	w.clock[SpoutData.GREAT] = -.5      # (it bubbles, and comes up)
	Run.shake = maxf(Run.shake, 8.0)
	Sound.play("groan", vent(SpoutData.GREAT), 2, .5)
	Run.toast(T(SpoutWords.GREAT if how == "hot" else SpoutWords.WHISTLE), Color("#9ad8d0"))
	People.add("odger", "spout_" + how)
	Rules.gain_char_xp(SpoutData.XP)
	Save.d.quests[SpoutData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SpoutData.QUEST)
	Sound.play("learn")
	Save.save()


static func now() -> String:
	return T(SpoutWords.STEPS["three" if capped() == 3 and _d().told else "asked"]).format({"n": _d().caps.filter(func(c): return c != "").size()})


# ---------------------------------------------------------------- the tub

static func near(p: Vector2) -> String: return "spout:tub" if on() and end() != "" and not Spill.lost("camp") and Run.fight <= 0 and p.distance_to(sq(SpoutData.TUB)) < 86 else ""
static func ready() -> bool: return Save.d.played - _d().bath > SpoutData.TUB_AGAIN
static func prompt(_what: String) -> String: return SpoutWords.P_TUB if ready() else SpoutWords.P_TUB_COLD
static func use(_what: String) -> void:
	if not ready(): return
	_d().bath = Save.d.played
	var by := 1.0 if end() == "hot" else SpoutData.TEPID
	Run.P.hp = minf(Run.P.max, Run.P.hp + Run.P.max * by)
	Run.P.mana = minf(Run.P.max_mana, Run.P.mana + Run.P.max_mana * by)
	Run.fade = 1.2
	Sound.play("hit_water", Run.P.position)
	Run.toast(T(SpoutWords.BATH[end()]), Color("#9ad8d0"))
	Save.save()


static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(SpoutData.QUEST)
	Save.d.erase("spout")
	var d := _d()
	if what != "first":
		d.state = "asked"
		Save.d.quests[SpoutData.QUEST] = {"state": "active", "n": 0}
	if what == "three": d.caps = ["stone", "earth", "plant", ""]
	if what in ["hot", "whistle"]:
		d.caps = ["stone", "earth", "plant", "steel" if what == "hot" else ""]
		d.end = what
		d.state = "done"
		Save.d.quests[SpoutData.QUEST].state = "done"
	world.enter_zone(SpoutData.ZONE, sq([104, 79.4]))


# ---------------------------------------------------------------- drawing: what stops them, and the tub

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if not on() or get_parent() != Run.zone or Run.P == null: return
	for m in 4:
		var p := mouth(m)
		if Run.P.position.distance_to(p) > 1300: continue
		var how: String = _d().caps[m]
		if how != "": _cap(p, how, 1.0, m)
		elif w.ice[m] > 0: _cap(p + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (2.0 if w.ice[m] < 4 else .5), "frost", 1.0, m)
		elif w.k[m] > 0: _cap(p, w.el[m], w.k[m], m)
	if end() != "" and Run.P.position.distance_to(sq(SpoutData.TUB)) < 1300: _tub(sq(SpoutData.TUB))
	if Run.talk_to == "spout:tub" and not Run.quiet: Look.wtext(self, Look.BODY, 14, T(prompt("")).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))


func _cap(p: Vector2, how: String, k: float, m: int) -> void:
	AshArt.put(self, "plug-" + {"stone": "rock", "earth": "earth", "steel": "steel", "plant": "roots", "frost": "ice"}[how], p, m * 1.3 if how != "steel" else 0.0, wide(SpoutData.MOUTHS[m]) / 48 * 2.9 * (.45 + .55 * k), Color(1, 1, 1, minf(1, .35 + k)), 4)


## An oval tub of staves as long as a person, with the water steaming in it.
func _tub(p: Vector2) -> void:
	AshArt.put(self, "tub-water", p, 0, 1.1, Color.WHITE if ready() else Color(.88, .92, .96))
	if ready() and Vale._soft != null:
		for b in 5:
			var h := fmod(Run.time / 3.6 + b * .2, 1.0)
			draw_texture_rect(Vale._soft, Rect2(p + Vector2(sin(b * 2.4) * 30 + h * 14 - 20, -h * 46 - 20), Vector2(40, 40) * (.6 + h)), false, Color(.95, .95, .93, .4 * sin(h * PI)))

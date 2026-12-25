class_name Sill
extends Node2D
## "One single stone", the quarry's fifth quest (v0.121, docs/zona-cantera-misiones.md §5; places and numbers in SillData, words in
## SillWords, who says what in SillTalk): the sill of the capital's west gate, which you step on each time you come in, is split in
## two, and they want another in one piece. Three ways: cut it with Jory (nine wedges that have to drink all the same, while what
## lives in the stone comes to the noise), find the sound one among six the capital never fetched (you knock, and listen), or bring
## down one of the Quiet Ones, with Berit and Ansel standing in front. What you send is what lies in the gate afterwards.
##
## Save.d.sill: state "" , "asked", "told" (they know at the quarry), "sent", "laid", "done"; cut "", "good", "cracked", "bench";
## sound: which of the six is; how "cut", "found", "quiet"; good; number; at: when it was sent, and then paid; seen: you have looked at
## it; rusk: he has told you; shoved: you moved them; out, left: how many hands it has gone, and when you last saw it; broke: they know;
## night: when they last tried the barrier.

const T := SillData.T
static var live: Sill = null
static var _world: GameWorld = null
static var _full = null
## While you are there. At the bed: {on, wet [9], strain, to, t, next, bucket, loose, bad, said}; the six: {knock: {i, at, r, t}};
## the ring: {fell, eyes}; gone: a stone that is leaving (until you do).
var bank := {}
var knock := {}
var fell := 0
var falling := -1.0
var leaving := ""
var _over: Node2D
var _words: Node2D
var _say := {}


static func tt(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * T
static func _d() -> Dictionary:
	var d = Save.d.get("sill")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.sill = {}
	Save.d.sill.merge({"state": "", "cut": "", "sound": SillData.MAYBE[randi() % SillData.MAYBE.size()], "how": "", "good": true, "number": 0, "at": 0.0, "seen": false, "rusk": false, "shoved": false, "out": 0, "left": 0.0, "broke": false, "night": -1e9, "knew": false})
	_full = Save.d.sill
	return Save.d.sill
static func _g(k: String, or_: Variant) -> Variant: return Save.d.sill.get(k, or_) if Save.d.get("sill") is Dictionary else or_
static func state() -> String: return _g("state", "")
static func how() -> String: return _g("how", "")
static func due() -> bool: return state() == "" and Colossus.works() and not Karma.hostile(QuarryData.ZONE)
static func on(zone := QuarryData.ZONE) -> bool: return live != null and is_instance_valid(live) and Run.zone != null and live.get_parent() == Run.zone and Run.zone.id == zone
## They are looking for a stone at the quarry.
static func looking() -> bool: return state() == "told"
## One of the nine is under the carts, and the ring can't be closed any more.
static func broken() -> bool: return how() == "quiet"
static func days() -> float: return (Save.d.played - float(_g("at", 0.0))) / KarmaData.DAY
static func split() -> bool: return state() == "done" and not _g("good", true) and days() >= SillData.BREAKS
## What it is now, for those who talk of it.
static func what() -> String: return "broke" if split() else "cracked" if not _g("good", true) and how() == "cut" else how()
static func cutting() -> bool: return on() and live.bank.get("on", false)


## Where somebody of the row is now, in place of their usual post ([] if nowhere else).
static func post(id: String) -> Array:
	if not looking(): return []
	if id == chalk() and _g("cut", "") != "": return SillData.CHALKS
	if id == chalk() and id != "jory": return SillData.CHALKS
	return SillData.POSTS.get(id, [])
static func chalk() -> String:
	for id in SillData.HELPS: if not OpenDoor.fell(id): return id
	return "jory"


## Before the zone is built: the stone that isn't in the ring any more.
static func on_map(map: Dictionary) -> void:
	if not broken(): return
	map.tiles.other.append("ring/")
	map.circles = map.circles.filter(func(c): return Vector2(c[0], c[1]).distance_to(sq(SillData.QUIET)) > 24)


static func lay(world: GameWorld, zone: Zone) -> void:
	live = null
	_world = world
	if not zone.id in [QuarryData.ZONE, SillData.GATE]: return
	live = Sill.new()
	live.name = "Sill"
	zone.add_child(live)
	if zone.id == SillData.GATE: return live._lay_gate(zone)
	live._lay_hill(world, zone)


func _lay_gate(zone: Zone) -> void:
	var s := Sill.state()
	if s == "": return
	var d := Sill._d()
	if s == "sent":
		d.state = "laid"
		Save.save()
	# (it only moves while nobody is looking)
	if Sill.broken() and Save.d.played - float(d.left) > SillData.AWAY and s != "sent": d.out = mini(int(d.out) + 1, SillData.FARTHEST)
	d.left = Save.d.played
	if Sill.fresh():
		for q in SillData.STACKS: Quarry._solid(zone, Vector2(q[0], q[1]), deg_to_rad(q[2]), Vector2(84, 60) * float(q[4]))
## Greystone's stone sells again in the capital.
static func fresh() -> bool: return state() == "done" and _g("good", true)


func _lay_hill(world: GameWorld, zone: Zone) -> void:
	var c := Sill.sq(SillData.BANK)
	var cut: String = Sill._g("cut", "")
	bank = {"on": false, "wet": [], "strain": 0.0, "to": 0, "t": 0.0, "next": 0, "bucket": 0, "loose": -1.0, "bad": -1.0, "said": 0.0, "stands": []}
	for i in SillData.WEDGES: bank.wet.append(1.0 if cut != "" else 0.0)
	# (the trench is in the way whether or not the stone is still in it)
	if Colossus.works(): Quarry._solid(zone, c, 0, SillData.BANK_SIZE * T + Vector2(22, 4))
	if Sill.looking(): Deep._disc(zone, Sill.sq(SillData.BARREL), 17, Zone.L_WALK)
	for i in SillData.STONES.size():
		var q: Array = SillData.STONES[i]
		if Sill.taken(i): continue
		Quarry._solid(zone, Sill.sq(q), deg_to_rad(q[2]), SillData.SIZE * T)
		if Sill.looking(): Spire._stand_in(world, Sill.sq(q), 1.1, "sill-stone%d" % i)
	if cut == "bench": Quarry._solid(zone, Sill.sq(SillData.BENCH), deg_to_rad(SillData.BENCH[2]), SillData.SIZE * T)
	_nights(world)


static func taken(i: int) -> bool: return how() == "found" and int(_g("number", 0)) == SillData.STONES[i][3]


## With the ring broken, the barrier has visitors again.
func _nights(world: GameWorld) -> void:
	if not Sill.broken() or not Sill.state() in ["laid", "done"]: return
	var d := Sill._d()
	if Save.d.played - float(d.night) < SillData.NIGHTS: return
	d.night = Save.d.played
	var lv := Rules.zone_levels(QuarryData.ZONE)
	for q in SillData.NIGHT:
		var e: Enemy = world.add_creature(Enemy.make(q[0], Sill.sq([q[1], q[2]]), roundi(lerpf(lv[0], lv[1], .5)), "normal"))
		e.set_meta("night", true)


## Where someone of the capital stands while there is this to see (Commission.home).
static func home(id: String) -> Variant: return SillData.RUSK if id == "carter" and waits() else null
static func facing(id: String) -> Variant: return PI if id == "carter" and waits() else null
static func waits() -> bool: return Run.zone != null and Run.zone.id == SillData.GATE and how() == "found" and state() in ["laid", "done"] and not _g("rusk", false)


# ---------------------------------------------------------------- the quest

static func begin() -> void:
	_d().state = "asked"
	Commission.start(SillData.QUEST)


static func tell() -> void:
	_d().state = "told"
	Save.save()


## The stone is chosen, and leaves for the capital.
static func send(way: String, good: bool, number := 0) -> void:
	var d := _d()
	d.merge({"state": "sent", "how": way, "good": good, "number": number, "at": Save.d.played, "seen": false}, true)
	Rules.gain_char_xp(SillData.XP)
	if on(): live.leaving = way
	Sound.play("creak", Run.P.position, 0, .6)
	Save.save()


static func pay() -> void:
	var d := _d()
	d.state = "done"
	d.at = Save.d.played
	Save.d.quests[SillData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SillData.QUEST)
	var xp: int = Quests.def(SillData.QUEST).xp
	Rules.gain_char_xp(xp)
	Karma.word(SillData.GATE, "good", SillData.WORD)
	People.add("gate_sergeant", "sill_laid")
	Run.toast(tt("Reward: +{xp} experience.").format({"xp": xp}), Color("#ffd76a"))
	Save.save()


## She has seen what was under the dust.
static func broke() -> void:
	var d := _d()
	if d.broke: return
	d.broke = true
	Karma.word(SillData.GATE, "bad", SillData.BAD.broke)
	People.add("gate_sergeant", "sill_broke")
	Save.save()


static func now() -> String:
	match state():
		"asked": return SillWords.STEPS.ask
		"told": return SillWords.STEPS.cracked if _g("cut", "") == "cracked" else SillWords.STEPS.choose
		"sent": return SillWords.STEPS.sent
	return SillWords.STEPS.pay


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if live == null or not is_instance_valid(live) or Run.zone == null or live.get_parent() != Run.zone or Run.P.storey != 0: return ""
	if Run.zone.id == SillData.GATE:
		# (you walk over it all the time: it only stops you when there is something new to see)
		var key := "%s%d%s" % [what(), int(_g("out", 0)), state() if state() in ["", "asked", "told"] else ""]
		if state() in ["", "asked", "told"]: key = "old"
		if live.get_meta("read", "") == key or p.distance_to(sill_at()) > 78 or (key == "old" and not (due() or state() in ["asked", "told"])): return ""
		if state() == "done" and not broken() and not (split() and not _g("broke", false)): return ""
		live.set_meta("key", key)
		return "sill:look"
	if not on(): return ""
	if broken():
		if p.distance_to(sq(SillData.QUIET)) < 54: return "sill:hole"
	if not looking(): return ""
	if live.bank.on:
		if p.distance_to(sq(SillData.BARREL)) < SillData.NEAR and live.bank.bucket < SillData.POURS: return "sill:barrel"
		if live.bank.bucket > 0 and near_wedge(p) >= 0: return "sill:pour"
	for i in SillData.STONES.size(): if _along(i, p) != INF: return "sill:knock:%d" % i
	return "sill:fell" if _d().shoved and p.distance_to(sq(SillData.QUIET)) < 76 and live.falling < 0 else ""


static func prompt(what_: String) -> String:
	return {"sill:barrel": SillWords.BARREL, "sill:pour": SillWords.POUR, "sill:fell": SillWords.FELL, "sill:look": SigneWords.LOOK, "sill:hole": SigneWords.LOOK}.get(what_, SillWords.KNOCK)


static func use(what_: String) -> void:
	if live == null or not is_instance_valid(live): return
	match what_.get_slice(":", 1):
		"look": live._look()
		"hole": live.say(SillWords.HOLE)
		"barrel":
			live.bank.bucket = SillData.POURS
			Sound.play("hit_water", sq(SillData.BARREL), -4, .9)
		"pour":
			live.bank.bucket -= 1
			live._wet(near_wedge(Run.P.position), SillData.DROP, "water")
		"knock":
			var i := int(what_.get_slice(":", 2))
			live._knock(i, _along(i, Run.P.position))
		"fell": live._fell()


func _look() -> void:
	set_meta("read", get_meta("key", ""))
	var d := Sill._d()
	if Sill.state() in ["", "asked", "told"]: return say(SillWords.SEE_OLD)
	if Sill.split(): return say(SillWords.BROKE)
	var first: bool = not d.seen
	d.seen = true
	Save.save()
	if first or not Sill.broken(): return say(SillWords.LAID["cracked" if not d.good else d.how])
	say(SillWords.MOVED[mini(int(d.out), 2) - 1 if int(d.out) > 0 else 0])


## Where it lies in the gate: a Quiet One goes home, a hand at a time.
static func sill_at() -> Vector2: return SillData.SILL + (Vector2(-SillData.PALM * int(_g("out", 0)), 0) if broken() and state() in ["laid", "done"] else Vector2.ZERO)


# ---------------------------------------------------------------- nine wedges

static func wedge(i: int) -> Vector2: return sq(SillData.BANK) + Vector2((i - (SillData.WEDGES - 1) / 2.0) * SillData.GAP, -SillData.BANK_SIZE.y * T / 2 - 3)
static func near_wedge(p: Vector2) -> int:
	var best := -1
	var bd := 74.0
	for i in SillData.WEDGES:
		var d := p.distance_to(wedge(i))
		if d < bd:
			bd = d
			best = i
	return best


static func start_cut() -> void:
	if not on() or live.bank.on or _d().cut != "": return
	var b: Dictionary = live.bank
	b.on = true
	b.t = 0.0
	b.next = 0
	b.strain = 0.0
	for i in SillData.WEDGES:
		b.wet[i] = 0.0
		b.stands.append(Spire._stand_in(_world, wedge(i), .26, "sill-wedge%d" % i))
	for id in ["jory", "roald", "aila"]: if Mates.by(id) != null: Mates.by(id).brave = 1
	_shout("jory", SillWords.V_START)


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("sill-")
static func hit(e: Enemy, el: String, form: String, at: Vector2) -> void:
	if not on() or not looking(): return
	if e.trouble.begins_with("sill-wedge"):
		if live.bank.on and el in SillData.WETS: live._wet(int(e.trouble.trim_prefix("sill-wedge")), SillData.TICK if form in ["channel", "beam", "orbit", "aura"] else SillData.DROP, el)
		return
	# (what weighs makes stone sound as well as a hand does)
	if not el in ["earth", "steel"] or live.knock.get("t", 9.0) < .5: return
	var i := int(e.trouble.trim_prefix("sill-stone"))
	var q: Array = SillData.STONES[i]
	live._knock(i, clampf((at - sq(q)).rotated(-deg_to_rad(q[2])).x / T, -1.9, 1.9))


func _wet(i: int, by: float, el: String) -> void:
	if i < 0: return
	for k in SillData.WEDGES:
		var share := by if k == i else by * SillData.BESIDE if absi(k - i) == 1 else 0.0
		if share <= 0: continue
		var was: float = bank.wet[k]
		bank.wet[k] = minf(1, was + share)
		if floorf(was * 3) != floorf(bank.wet[k] * 3): Sound.play("creak", Sill.wedge(k), -5, .8 + .5 * bank.wet[k])
	var p := Sill.wedge(i)
	Run.ring(p.x, p.y, 17, Color(MagicData.ELEMENTS[el].c), .3)


static func _shout(id: String, s: String) -> void:
	var m := Mates.by(id)
	if m != null and m.standing(): m.say(s, true)


func _cut(dt: float) -> void:
	var b := bank
	if b.loose >= 0: b.loose += dt
	if b.bad >= 0: b.bad += dt
	if not b.on: return
	b.t += dt
	b.said -= dt
	# what comes to the noise, as long as there is noise
	if b.next < SillData.COME.size() and b.t >= SillData.COME[b.next][0]:
		var kinds: Array = SillData.COME[b.next][1]
		var from := Sill.sq(SillData.FROM[b.next % SillData.FROM.size()])
		for i in kinds.size(): Run.after(i * .5, func(): if Sill.cutting():
			var e := Quarry._rise(kinds[i], from + Vector2((i - 1) * 42, (i % 2) * 34))
			e.aggro = true
			e.set_meta("cut", true))
		Sill._shout("jory", SillWords.V_COME[b.next % SillWords.V_COME.size()])
		b.next += 1
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.trouble != "" or e.position.distance_to(Sill.sq(SillData.BANK)) > 260: continue
		for i in SillData.WEDGES: if e.position.distance_to(Sill.wedge(i)) < SillData.TROD_NEAR: b.wet[i] = maxf(0, b.wet[i] - SillData.TROD * dt)
	var most: float = b.wet.max()
	var gap: float = most - b.wet.min()
	b.to = b.wet.find(most)
	if gap > SillData.UNEVEN:
		b.strain += (gap - SillData.UNEVEN + .1) * SillData.PULLS * dt
		if b.said <= 0:
			b.said = 3.2
			Sill._shout("jory", SillWords.V_CREAK[randi() % SillWords.V_CREAK.size()])
			Sound.play("groan", Sill.wedge(b.to), -3, 1.3)
	else: b.strain = maxf(0, b.strain - SillData.HEALS * dt)
	if b.strain >= 1: _ends(false)
	elif b.wet.min() >= .985: _ends(true)


func _ends(whole: bool) -> void:
	var c := Sill.sq(SillData.BANK)
	bank.on = false
	for e in bank.stands: if is_instance_valid(e):
		e.no_death = true
		e.hp = 0
	bank.stands = []
	bank["loose" if whole else "bad"] = 0.0
	Sill._d().cut = "good" if whole else "cracked"
	Run.shake = maxf(Run.shake, .5)
	Sound.play("hit_earth", c, 6, .5 if whole else .9)
	Sound.play("bell" if whole else "creak", c, -8 if whole else 4, 2.2 if whole else .5)
	Sill._shout("jory", SillWords.V_LOOSE if whole else SillWords.V_SPLIT)
	# (with no more creaking, what was left of them loses interest)
	for e: Enemy in Run.E: if e.get_meta("cut", false) and e.hp > 0 and e.position.distance_to(Run.P.position) > 200:
		e.no_death = true
		e.hp = 0
	Rules.gain_char_xp(SillData.XP)
	Save.save()


# ---------------------------------------------------------------- six stones

## How far along one of them you are (squares from its middle), if you are beside it; or INF.
static func _along(i: int, p: Vector2) -> float:
	var q: Array = SillData.STONES[i]
	var l := (p - sq(q)).rotated(-deg_to_rad(q[2])) / T
	return clampf(l.x, -1.9, 1.9) if absf(l.x) < SillData.SIZE.x / 2 + .9 and absf(l.y) < SillData.SIZE.y / 2 + .95 else INF


## How well it sings there: 0 to 1.
static func rings(i: int, x: float) -> float: return 1.0 if i == _d().sound else clampf(absf(x - float(SillData.STONES[i][5])) / SillData.RINGS, 0, 1)


func _knock(i: int, x: float) -> void:
	if x == INF: return
	var r := Sill.rings(i, x)
	var q: Array = SillData.STONES[i]
	var at := Sill.sq(q) + Vector2(x * T, 0).rotated(deg_to_rad(q[2]))
	knock = {"i": i, "x": x, "r": r, "t": 0.0}
	Sound.play("hammer", at, -2, .7 + .5 * r)
	if r > SillData.HALF: Sound.play("bell", at, -16 + 9 * r, 2.4 + .5 * r)
	else: Sound.play("hit_earth", at, -4, .6)
	Run.ring(at.x, at.y, 14 + 40 * r, Color("#e8e0cc"), .2 + .5 * r)
	say(SillWords.SOUND.sings if r >= SillData.SINGS else SillWords.SOUND.half if r >= SillData.HALF else SillWords.SOUND.dry)
	_say.t = -1.5      # (the dust first, and then what you make of it)


# ---------------------------------------------------------------- one of the nine

## You move the two of them out of the way.
static func shove() -> void:
	_d().shoved = true
	Karma.shift(SillData.KARMA.quiet)
	Karma.word(QuarryData.ZONE, "bad", SillData.BAD.quiet)
	var from := Run.P.position
	var el: String = Save.d.first
	Run.ring(from.x, from.y, 150, Color(MagicData.ELEMENTS[el].c), .5)
	Run.shake = maxf(Run.shake, .3)
	Sound.play("hit_" + el, from, 2, .8)
	for id in ["berit", "ansel"]:
		var m := Mates.by(id)
		if m == null: continue
		People.add(id, "sill_shoved" if id == "berit" else "sill_shoved_him")
		var u := (m.position - sq(SillData.QUIET)).normalized().rotated(.5 if id == "berit" else -.5)
		m.kx = u.x * SillData.SHOVE
		m.ky = u.y * SillData.SHOVE
		m.home = m.position + u * 130
		if id == "ansel":
			m.hp = 0
			m.mind = "down"
			m.down_t = MateData.DOWN
	_shout("berit", SillWords.V_SHOVED_ONE if Mates.by("ansel") == null else SillWords.V_SHOVED)
	Save.save()


func _fell() -> void:
	var at := Sill.sq(SillData.QUIET)
	Run.ring(at.x, at.y, 40, Color(MagicData.ELEMENTS[Save.d.first].c), .5)
	Run.shake = maxf(Run.shake, .25 + .15 * fell)
	Sound.play("hit_earth", at, 2, .6 - .08 * fell)
	Sound.play("heart", at, -4 + 4 * fell, .5)
	say(SillWords.FELLING[mini(fell, 2)])
	fell += 1
	if fell < SillData.FELLS: return
	falling = 0.0


func _falls(dt: float) -> void:
	if falling < 0: return
	var was := falling
	falling += dt
	if was < 2.4 and falling >= 2.4: say(SillWords.EYES)
	if falling < 5.6: return
	falling = -1.0
	Sill.send("quiet", true)
	Sill._world.enter_zone(QuarryData.ZONE, Sill.sq(SillData.HOME))
	Run.after(1.2, func(): if Sill.on(): Sill.live.say(SillWords.CARTED))


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	live._cut(dt)
	live._falls(dt)
	if not live.knock.is_empty(): live.knock.t += dt


static func rehearse(world: GameWorld, what_: String) -> void:
	Colossus.rehearse(world, "works")
	Save.d.sill = {}
	Save.d.quests.erase(SillData.QUEST)
	var d := _d()
	if what_ == "ask": return world.enter_zone(SillData.GATE, SillData.SILL + Vector2(-130, 0))
	Save.d.quests[SillData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [SillData.QUEST]
	d.state = "told"
	match what_:
		"thora":
			d.state = "asked"
			return world.enter_zone(QuarryData.ZONE, sq(ColossusData.WORK.thora) + Vector2(-20, 90))
		"cut": return world.enter_zone(QuarryData.ZONE, sq(SillData.POSTS.jory) + Vector2(50, -50))
		"stones": return world.enter_zone(QuarryData.ZONE, sq(SillData.CHALKS) + Vector2(60, 30))
		"quiet": return world.enter_zone(QuarryData.ZONE, sq(SillData.QUIET) + Vector2(150, 170))
	d.merge({"state": "laid", "how": "cut" if what_ in ["broke", "cracked"] else what_.trim_suffix("_laid"), "good": not what_ in ["cracked", "broke"], "number": SillData.STONES[d.sound][3] if what_ == "found_laid" else 0, "at": Save.d.played}, true)
	if d.how == "cut": d.cut = "good" if d.good else "cracked"
	d.knew = not d.good
	if what_ == "broke":
		d.merge({"state": "done", "seen": true, "at": Save.d.played - (SillData.BREAKS + .1) * KarmaData.DAY}, true)
		Save.d.quests[SillData.QUEST].state = "done"
		Save.d.pinned = []
	world.enter_zone(SillData.GATE, SillData.SILL + Vector2(-150, 0))


# ---------------------------------------------------------------- how it looks

func _ready() -> void:
	z_index = 1
	for spec in [["_over", 5], ["_words", 8]]:
		var n := Node2D.new()
		n.z_index = spec[1]
		n.z_as_relative = false
		add_child(n)
		set(spec[0], n)
	_over.draw.connect(func(): SillArt.over(_over, self))
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)


func say(s: String) -> void: _say = {"text": s, "t": 0.0}


func _process(dt: float) -> void:
	if not _say.is_empty():
		_say.t += dt
		if _say.t > 3.2 + _say.text.length() * .045 or (_say.t > 2.6 and Run.P.move != Vector2.ZERO): _say = {}
	queue_redraw()
	_over.queue_redraw()
	_words.queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone: return
	if Run.zone.id == SillData.GATE: SillArt.gate(self)
	else: SillArt.hill(self)


func _draw_words() -> void:
	if Run.quiet: return
	if not _say.is_empty() and _say.t > 0 and Run.P != null:
		TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), tr(_say.text), minf(1, _say.t * 5))
		return
	if Run.talk_to.begins_with("sill:"): Look.wtext(_words, Look.BODY, 13, tr(Sill.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

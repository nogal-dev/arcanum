extends RefCounted
## "The open door", the quarry's second quest (v0.118, docs/zona-cantera-misiones.md §2): Dunstan at the stakes, the night at the
## bottom of the pit, the light, the fires, Rook and what he offers, the charge and who falls in it, and the days after.
## Run one part alone: node tools/godot/test.mjs door <part>   (parts named look... only take pictures)

const PARTS := ["before", "forced", "dusk", "laid", "few", "light", "way", "fire", "relight", "behind", "tie", "free", "kill", "count", "charge", "fall", "help", "asking", "offer", "keys", "lie", "truth", "turned", "again", "out", "friends", "edge", "round", "after", "sad", "ways", "panel", "sneak", "alone", "aside", "helper", "selfish", "weak_helps", "weak_not", "speed"]
const T := 48.0
var t
var P: Player
var safe := false


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if part in ["sneak", "alone", "aside", "helper", "selfish", "weak_helps", "weak_not", "speed"] and not only.has(part): continue       # (measures, only when asked for)
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			Run.fixed_random = -1
			Run.dialog_next = {}
			if t.main.dialog.visible: t.main.dialog.close()
			TranslationServer.set_locale("en")
			await call("_" + part)


const HELD := {"state": "held", "carts": 2, "first": true, "mouths": {"east": "whole", "west": "half", "north": "whole"}}
## The barrier is down at the pit, and nobody has looked over it yet.
func _due(extra := {}) -> void:
	var x := {"seals": [], "quarry": HELD.duplicate(true), "quests": {"mouths": {"state": "done", "n": 0}}, "troubles": {"rockslide": {"state": "done", "el": "earth", "fit": "good", "at": 0.0, "razed": false}}}
	x.merge(extra, true)
	await t.from_save("mid", "quarry", Vector2(107.4, 38.2) * T, x)
	_ready_()


## The night (or what comes after it), as the test panel begins it.
func _night(what := "rook", extra := {}) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268), extra)
	OpenDoor.rehearse(t.main.world, what)
	await t.step(4)
	_ready_()


func _ready_() -> void:
	P = t.player()
	t.main.world.test_input = {}
	Run.banner.t = 0.0
	Run.fade = 0.0


func _d() -> Dictionary: return OpenDoor._d()
func _until(what: Callable, most := 900) -> bool:
	for k in most:
		if what.call(): return true
		if safe: P.hp = P.max
		await t.step(1)
	return false
func _theirs() -> Array: return Run.E.filter(func(e): return e.camp == "pit")
func _hear(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _pick(d: Dictionary, label: String) -> bool:
	for o in d.get("options", []): if o.label == Quarry.T(label):
		o.fn.call()
		return true
	return false
func _next() -> Dictionary: return Run.dialog_next
func _exit(to: String) -> Dictionary: return Run.zone.def.exits.filter(func(x): return x.to == to)[0]
## In the dark, far from everybody.
func _hide() -> void:
	P.position = Vector2(84.0, 74.0) * T
	Sight._was = Vector2.INF
	Sight._lit = [-9.0, 0.0]


# ---------------------------------------------------------------- before

func _before() -> void:
	await _due()
	t.check(OpenDoor.due(), "with the barrier down at the pit, it is time to look over it")
	t.check(OpenDoor.door() == "closed" and OpenDoor.holds(_exit("deep1")) == DoorWords.SHUT, "the mine is shut from this side")
	var pit := Run.E.filter(func(e): return e.hp > 0 and e.trouble == "" and Heights.level(Run.zone, e.position) < .5 and e.position.distance_to(Vector2(78, 52) * T) < 1300)
	t.check(pit.is_empty(), "and nothing is left in the pit, not even its guardian (%d)" % pit.size())
	t.check(await _until(func(): return DoorWords.D_CALL.has(Mates.by("dunstan").say_text), 700), "Dunstan calls you to the stakes")
	t.check(_hear("thora").text == DoorWords.T_ASK_HIM, "Thora sends you to him")
	# up to the mine's door
	P.position = OpenDoor.w.adit + Vector2.from_angle(OpenDoor.w.down) * 70
	await t.step(3)
	t.check(Run.talk_to == "night:door", "you can look at the blocks (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(2)
	t.check(QuarryHomes.live._say.get("text", "") == DoorWords.SHUT, "and see that they were put there from outside")
	P.position = OpenDoor.w.adit + Vector2.from_angle(OpenDoor.w.down) * 10
	await t.step(30)
	t.check(Save.d.zone == "quarry", "you can't go in")
	t.check(OpenDoor.near(Vector2(107.4, 38.2) * T) == "", "nothing of it up at the barrier")


## Whoever has already been in the mine, or has them against you, finds it open.
func _forced() -> void:
	await _due({"seals": ["stone"]})
	t.check(OpenDoor.been() and OpenDoor.door() == "forced" and OpenDoor.holds(_exit("deep1")) == "", "if you had already been in, it is open")
	t.check(OpenDoor.due(), "and Dunstan wants a word all the same")
	var d := _hear("dunstan")
	_pick(d, DoorWords.Q_IN)
	t.check(_next().text == DoorWords.D_IN_BEEN, "he thought it was you")
	await _due({"seals": [], "quarry": {}, "quests": {}, "troubles": {"rockslide": {"state": "done", "el": "earth", "fit": "bad", "at": 0.0, "razed": true}}})
	t.check(not OpenDoor.due() and OpenDoor.door() == "forced", "with their road under the rocks, nobody keeps the outlaws out")
	await _due({"quarry": {}, "quests": {}})
	t.check(not OpenDoor.due() and OpenDoor.door() == "closed", "before the barrier goes down, it is shut and nobody speaks of it")


func _dusk() -> void:
	await _due()
	var d := _hear("dunstan")
	t.check(d.text == DoorWords.D_LOOK, "Dunstan shows you the empty pit")
	t.check(_pick(d, DoorWords.Q_IN) and _next().text == DoorWords.D_IN, "and tells you what he fears")
	t.check(_pick(_next(), DoorWords.Q_STAY), "you stay until dark")
	_ready_()
	t.check(OpenDoor.night() and Sight.night and Hearth.is_dark(), "it is night")
	t.check(Save.d.quests.door.state == "active" and Save.d.pinned.has("door"), "the quest is in the journal")
	t.check(Save.d.people.has("dunstan") and Quests.def("door").giver == "dunstan", "and it is Dunstan's")
	t.check(P.position.distance_to(OpenDoor.sq(DoorData.YOU)) < 60, "you are at the barrier")
	t.check(OpenDoor.w.scene == "open", "the first look begins")
	await _until(func(): return OpenDoor.glancing(), 300)
	t.check(OpenDoor.glancing() and OpenDoor.look_away() != null, "the view goes down to them")
	t.check(await _until(func(): return t.main.dialog.visible, 1200), "and Thora says what there is to do")
	t.check(_d().told, "once")


# ---------------------------------------------------------------- the night

func _laid() -> void:
	await _night()
	var them := _theirs()
	t.check(them.size() == 12, "twelve of them, Rook among them (%d)" % them.size())
	for e in them:
		t.check(e.role in ["lookout"] or not Run.zone.bad_step(e.position, e.r - 2), "%s has room" % e.role)
		t.check(Sight.aware(e), "%s has no idea" % e.role)
	for q in DoorData.WATCH: if q.has("route"):
		for p in q.route: t.check(not Run.zone.bad_step(OpenDoor.sq(p), 12), "the rounds of %s pass by %s" % [q.id, p])
	t.check(Mates.people().size() == 8, "the eight quarrymen wait (%d)" % Mates.people().size())
	for m in Mates.people(): t.check(not Run.zone.bad_step(m.position, 11), "%s has room" % m.id)
	t.check(not Run.E.any(func(e): return e.camp == "" and e.trouble == ""), "no creature anywhere")
	t.check(not Run.E.any(func(e): return e.camp == "quarry"), "and their old camp stands empty")
	# a while with nobody bothering them, up on the step south of the pit: nobody raises anything, and those who go round go round
	for at in [["rounds", [74.0, 74.0]], ["edge", [66.0, 27.4]]]:
		P.position = OpenDoor.sq(at[1])
		Sight._was = Vector2.INF
		var e := OpenDoor.who(at[0])
		var was := e.position
		var far := 0.0
		for k in 60:
			await t.step(6)
			far = maxf(far, e.position.distance_to(was))
		t.check(far > 120, "%s goes round (%d)" % [at[0], far])
		t.check(them.all(func(x): return Sight.aware(x)), "and none of them has any idea of you")
	t.check(OpenDoor.w.tap > 5, "and Rook works at his staple")


func _few() -> void:
	await _due({"camps": {"quarry": 0.0}})
	Save.d.camps.quarry = Save.d.played
	OpenDoor.dusk()
	_ready_()
	t.check(_d().few and _theirs().size() == 7, "with their camp already broken, there are seven (%d)" % _theirs().size())
	OpenDoor.w.scene = ""
	t.check(_hear("thora").text.contains(DoorWords.T_KNOW_YOU), "and they know your face")
	t.check(_hear("merrin").text == DoorWords.M_SEVEN, "Merrin has counted them")


func _light() -> void:
	await _night()
	var f := OpenDoor.sq(DoorData.FIRES[0])
	for id in ["rounds", "lookout"]: OpenDoor.who(id).wits.lamp = false
	t.check(Sight.lit(f + Vector2(0, 70)) > .5, "by a fire you are in plain sight (%.2f)" % Sight.lit(f + Vector2(0, 70)))
	t.check(Sight.lit(Vector2(76.0, 56.4) * T) < SightData.LIT, "between two of them, it is dark (%.2f)" % Sight.lit(Vector2(76.0, 56.4) * T))
	# somebody with a lantern, face to face, and the same without it
	var e := OpenDoor.who("ramp1")
	for o in _theirs(): if o != e and o.role != "rook": o.no_death = true; o.hp = 0
	OpenDoor.w.fires = []
	OpenDoor.w.lamp = false
	e.wits.merge({"face": 0.0, "sweep": 0.0, "mood": "calm", "sure": 0.0}, true)
	e.rotation_face = 0.0
	P.position = e.position + Vector2(150, 0)
	await t.step(2)
	t.check(Sight.sees(e, P.position) > 0, "a lantern on you gives you away")
	P.position = e.position + Vector2(-150, 0)
	await t.step(8)
	e.wits.merge({"mood": "calm", "sure": 0.0}, true)
	await t.step(30)
	t.check(e.wits.sure == 0, "and behind it you are nobody")
	e.wits.lamp = false
	P.position = e.position + Vector2(150, 0)
	Sight._lit = [-9.0, 0.0]
	t.check(Sight.sees(e, P.position) == 0, "without it, they look straight at you and there is nothing there")
	P.position = e.position + Vector2(60, 0)
	Sight._lit = [-9.0, 0.0]
	t.check(Sight.sees(e, P.position) > 0, "but not two steps away")


## From where you can drop into the dark to the back of the one by the door, without a light that doesn't move.
func _way() -> void:
	await _night()
	for o in _theirs(): if not o.wits.route.is_empty() or o.role == "lookout": o.wits.lamp = false
	var S := 30.0
	var lit := {}
	var dark := func(c: Vector2i) -> bool:
		if not lit.has(c):
			var p := Vector2(c) * S
			lit[c] = not Run.zone.bad_step(p, 13) and Heights.level(Run.zone, p) < .5 and Sight.lit(p) < SightData.LIT and not _theirs().any(func(e): return e.role != "rook" and e.wits.route.is_empty() and e.role != "lookout" and e.position.distance_to(p) < SightData.TOUCH + 14)
		return lit[c]
	var goal: Vector2 = OpenDoor.rook().position + Vector2(-10, 160)
	var from := []
	for name in ["south", "west", "north", "ramp", "north, with that fire out"]:
		if name.ends_with("out"):
			OpenDoor.w.fires[1].lit = false
			OpenDoor.w.fires[1].k = 0.0
			lit.clear()
		var at: Array = {"south": [84.0, 68.0], "west": [57.0, 50.4], "north": [87.6, 39.4], "ramp": [97.6, 50.4]}[name.get_slice(",", 0)]
		var c := Vector2i((OpenDoor.sq(at) / S).round())
		var seen := {c: true}
		var q := [c]
		var got := INF
		while not q.is_empty() and seen.size() < 9000:
			var a: Vector2i = q.pop_front()
			got = minf(got, (Vector2(a) * S).distance_to(goal))
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if seen.has(a + d) or not dark.call(a + d) or (name.begins_with("north") and (a + d).y * S > 42.4 * T): continue      # (along the foot of the wall)
				seen[a + d] = true
				q.append(a + d)
		from.append("%s %d" % [name, got])
		if name == "north": t.check(got > 220, "along the wall, from the barrier's side, the light of a fire is in the way (%d away)" % got)
		else: t.check(got < 150, "from the %s there is a dark way to his back (%d away)" % [name, got])
	print("   how near to his back the dark takes you: ", from)


# ---------------------------------------------------------------- the fires

func _fire() -> void:
	await _night()
	_hide()
	var f: Dictionary = OpenDoor.w.fires[2]
	Combat.hit_enemy(f.body, 6, "earth", Rules.mods_for("earth", "orb"), {"form": "orb"})
	t.check(f.lit, "earth does nothing to a fire")
	Combat.hit_enemy(f.body, 6, "water", Rules.mods_for("water", "orb"), {"form": "orb"})
	t.check(not f.lit, "water puts it out")
	await t.step(30)
	t.check(f.k < .1 and Sight.lit(f.c + Vector2(0, 70)) < .3, "and it is dark there (%.2f)" % Sight.lit(f.c + Vector2(0, 70)))
	t.check(await _until(func(): return f.who != null, 200), "somebody misses it")
	var e: Enemy = f.who
	t.check(DoorWords.DOUSED.has(e.say_text), "says so (%s)" % e.say_text)
	t.check(await _until(func(): return e.wits.mood == "look", 500), "and goes to it")
	t.check(absf(wrapf(e.rotation_face - (f.c - e.position).angle(), -PI, PI)) < .7, "with their eyes on the ashes")
	t.check(await _until(func(): return f.lit, 420), "until it burns again")
	t.check(Sight.aware(e) and _theirs().all(func(x): return Sight.aware(x)), "and nobody thinks anything of it")
	Combat.hit_enemy(f.body, 6, "frost", Rules.mods_for("frost", "orb"), {"form": "orb"})
	Combat.hit_enemy(f.body, 6, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	t.check(f.lit, "fire lights it, of course")


## A real spell, thrown at the fire from the dark.
func _relight() -> void:
	await _night("rook", {"mastery": 6})
	Save.d.slots[0] = {"el": "water", "form": "orb"}
	Rules.invalidate()
	var f: Dictionary = OpenDoor.w.fires[2]
	P.position = f.c + Vector2(260, 190)
	safe = true
	t.main.world.test_input = {"aim": f.c, "slots": [true, false, false, false]}
	t.check(await _until(func(): return not f.lit, 200), "a water orb thrown at it puts it out")
	t.main.world.test_input = {}
	t.check(not Bandits.alarmed("pit"), "and nobody shouts")


# ---------------------------------------------------------------- Rook

func _to_rook() -> void:
	for o in _theirs(): if o.role in ["rounds"]: o.position = Vector2(84, 57) * T
	P.position = OpenDoor.rook().position + Vector2(-6, 46)
	Sight._was = Vector2.INF
	await t.step(3)


func _behind() -> void:
	await _night()
	await _to_rook()
	var e := OpenDoor.rook()
	t.check(Run.talk_to == "behind" and Sight.back_to(P.position) == e, "you can take him from behind (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(3)
	t.check(e.yielded == "asking" and t.main.dialog.visible, "he puts his hands up, and talks")
	t.check(t.main.dialog._text.text == DoorWords.R_TAKEN, "he knows who you are")
	var d := _hear("foe")
	t.check(d.options.size() == 4 and d.portrait == "rook", "what is he after, let him go, tie him, finish him (%d)" % d.options.size())
	_pick(d, DoorWords.Q_LISTEN)
	t.check(_next().text == DoorWords.R_OFFER and _next().options.size() == 4, "three nights, and half of it yours")


func _asked() -> Enemy:
	await _to_rook()
	Sight.take()
	await t.step(2)
	return OpenDoor.rook()


func _tie() -> void:
	await _night()
	var e: Enemy = await _asked()
	var xp0: float = Save.d.cxp + Save.d.lvl * 1e6
	_pick(_hear("foe"), DoorWords.Q_TIE)
	t.check(_next().text == DoorWords.R_TIED, "he asks for one thing")
	_pick(_next(), QuarryWords.Q_BYE)
	await t.step(4)
	t.check(e.yielded == "tied" and _d().rook == "tied" and _d().out.has("rook"), "Rook is tied up")
	t.check(OpenDoor.w.scene == "count", "and that is the end of it")
	var down := Mates.people().filter(func(m): return Heights.level(Run.zone, m.position) < .5).size()
	t.check(down == 7, "they all come down but Berit (%d)" % down)
	for m in Mates.people(): t.check(not Run.zone.bad_step(m.position, 11), "%s has room by the door" % m.id)
	t.check(_theirs().all(func(o): return o.yielded == "tied"), "and the rest are tied up as well")
	t.check(await _until(func(): return t.main.dialog.visible, 1300), "somebody counts, one runs, and Thora wants a word")
	t.check(OpenDoor.w.cut > .9, "with the rope cut")
	var d := _hear("thora")
	t.check(d.text == DoorWords.T_UNSEEN.tied, "nobody saw you")
	_pick(d, DoorWords.Q_ROOK)
	_pick(_next(), DoorWords.Q_TAKE.format({"xp": 520}))
	await t.step(4)
	_ready_()
	t.check(OpenDoor.state() == "done" and OpenDoor.end() == "unseen", "dawn, and it is done")
	t.check(Save.d.cxp + Save.d.lvl * 1e6 > xp0, "with its experience")
	t.check(not Sight.night and _theirs().is_empty(), "nothing of the night is left")
	t.check(OpenDoor.door() == "gap" and OpenDoor.holds(_exit("deep1")) == "", "there is a gap in the mine's door for you")
	t.check(not OpenDoor.absent("hedda") and not OpenDoor.absent("wilmot"), "two families are back")
	t.check(not OpenDoor.absent("rook") and Run.people.rook.at.distance_to(OpenDoor.sq(DoorData.WHEEL)) < 120, "and Rook is by the wheel")
	for id in ["hedda", "wilmot", "rook"]: t.check(not Run.zone.bad_step(Run.people[id].at, 10), "%s has room" % id)
	t.check(Save.d.quests.door.state == "done" and not Save.d.pinned.has("door"), "the journal says so")
	t.check(Bandits.broken("quarry"), "and nobody is left in their camp")


func _free() -> void:
	await _night()
	await _asked()
	_pick(_hear("foe"), DoorWords.Q_FREE)
	t.check(_next().text == DoorWords.R_FREE, "he leaves you the crate")
	_pick(_next(), QuarryWords.Q_BYE)
	t.check(await _until(func(): return OpenDoor.w.scene == "count", 400), "two whistles, and it is over")
	await t.step(4)
	t.check(_theirs().is_empty(), "they have all gone with him (%d)" % _theirs().size())
	t.check(await _until(func(): return t.main.dialog.visible, 1300), "Thora wants a word")
	t.check(_hear("thora").text == DoorWords.T_UNSEEN.free, "about those who left")
	OpenDoor.dawn("unseen")
	_ready_()
	t.check(_d().rook == "free" and OpenDoor.absent("rook"), "he isn't tied to any wheel")


func _kill() -> void:
	await _night()
	var e: Enemy = await _asked()
	_pick(_hear("foe"), DoorWords.Q_KILL)
	t.check(await _until(func(): return OpenDoor.w.scene == "count", 200), "with Rook dead, it is over too")
	t.check(not is_instance_valid(e) or e.hp <= 0, "he is dead")
	t.check(_d().rook == "dead" and _d().killed == 0, "and it is on you (his is not one more of theirs)")
	OpenDoor.dawn("unseen")
	_ready_()
	t.check(OpenDoor.absent("rook"), "nobody at the wheel")
	var said := {}
	for k in 30: said[_hear("dunstan").text] = 1
	t.check(DoorWords.D_ROOK.dead.any(func(x): return said.has(x)), "Dunstan buried him")


## Everything after the last one is down: who counts, who runs, and where the view goes.
func _count() -> void:
	await _night()
	await _asked()
	OpenDoor.answer(OpenDoor.rook(), BanditData.BIND)
	await t.step(2)
	var top := 0.0
	var looked := 0.0
	for k in 1000:
		if OpenDoor.w.runner.size(): top = maxf(top, Heights.level(Run.zone, OpenDoor.w.runner.p))
		looked = maxf(looked, OpenDoor.look_away().length())
		if OpenDoor.w.scene == "end": break
		await t.step(1)
	t.check(top > .5 and looked > 300, "the thirteenth is up on the step, and the view goes there (%.1f, %d)" % [top, looked])
	t.check(OpenDoor.w.scene == "end" and not OpenDoor.glancing(), "and comes back")


# ---------------------------------------------------------------- it goes wrong

func _charge() -> void:
	await _night("charge")
	safe = true
	P.position = Vector2(94.4, 44.4) * T
	t.check(await _until(func(): return OpenDoor.charging(), 60), "they see you, and Thora shouts")
	t.check(_d().seen, "that is not forgotten")
	var run := Mates.people().filter(func(m): return m.mind == "go").size()
	t.check(run == 7, "seven come down running (%d)" % run)
	t.check(Mates.by("berit").mind == "stay", "and Berit keeps the gate")
	t.check(await _until(func(): return Mates.people().filter(func(m): return Heights.level(Run.zone, m.position) < .5).size() >= 6, 900), "they are down there in time (%d)" % Mates.people().filter(func(m): return Heights.level(Run.zone, m.position) < .5).size())
	t.check(_theirs().filter(func(e): return e.aggro).size() >= 8, "against all of theirs (%d)" % _theirs().filter(func(e): return e.aggro).size())
	t.check(await _until(func(): return OpenDoor.rook() != null and OpenDoor.rook().yielded == "asking", 900), "Rook tips the crate and sits down to wait")
	t.check(OpenDoor.w.tip > 1.5, "half of it is gone")
	var r := OpenDoor.rook().hp
	await t.step(60)
	t.check(OpenDoor.rook().hp == r, "nobody strikes him")


## Whoever falls and nobody covers.
func _fall() -> void:
	await _night("charge")
	safe = true
	OpenDoor.w.scene = ""
	Bandits.alarm("pit")
	await t.step(3)
	for e in _theirs(): if e.role != "rook": e.no_death = true; e.hp = 0
	var m := Mates.by("roald")
	var j := Mates.by("jory")
	for o in Mates.people(): if not o in [m, j]: o.position = OpenDoor.sq(DoorData.POSTS[o.id])
	for o in Mates.people(): o.mind = "stay" if o != m else o.mind; o.home = o.position
	m.position = Vector2(84, 57) * T
	j.position = Vector2(66, 56) * T
	j.home = j.position
	P.position = Vector2(95, 46) * T
	OpenDoor.w.charge = true
	Mates.hurt(m, 1e5, "", m.position + Vector2(20, 0))
	Mates.hurt(j, 1e5, "", j.position + Vector2(20, 0))
	t.check(m.mind == "down" and m.lasts > 0 and j.lasts == 0, "Roald may not get up; Jory always does")
	await t.step(2)
	t.check(OpenDoor.calls().has(m), "an arrow says where he is")
	await t.step(300)
	t.check(m.bled > 4 and m.mind == "down", "with nobody by him, he bleeds (%.1f)" % m.bled)
	for o in Mates.people(): if o != m and o.mind == "follow": o.mind = "stay"
	await t.step(420)
	t.check(m.dead and _d().dead == ["roald"], "and he dies (%s)" % str(_d().dead))
	t.check(j.standing() and not _d().dead.has("jory"), "Jory is on his feet")


## The same, with you beside him.
func _help() -> void:
	await _night("charge")
	safe = true
	Bandits.alarm("pit")
	await t.step(3)
	for e in _theirs(): if e.role != "rook": e.no_death = true; e.hp = 0
	var m := Mates.by("aila")
	m.position = Vector2(84, 57) * T
	Mates.hurt(m, 1e5, "", m.position + Vector2(20, 0))
	P.position = m.position + Vector2(40, 0)
	t.check(await _until(func(): return m.standing(), 700), "with you beside her, she gets up (%.1f bled)" % m.bled)
	t.check(_d().dead.is_empty(), "and nobody has died")


## Seen, and everybody down: Rook has nothing left to offer, and it ends with half a crate.
func _asking() -> void:
	await _night("charge")
	safe = true
	Bandits.alarm("pit")
	await t.step(3)
	for e in _theirs(): if e.role != "rook": e.yielded = "tied"; OpenDoor.out(e)
	t.check(OpenDoor.now() == DoorWords.STEPS.rook, "only the one by the door is left")
	P.position = Vector2(80, 50) * T
	t.check(await _until(func(): return OpenDoor.rook().yielded == "asking", 900), "waiting")
	P.position = OpenDoor.rook().position + Vector2(20, 50)
	await t.step(4)
	t.check(Run.talk_to == "foe", "you can go to him (%s)" % Run.talk_to)
	var d := _hear("foe")
	t.check(d.text == DoorWords.R_SEEN and d.options.size() == 3, "he has nothing to offer now (%d)" % d.options.size())
	OpenDoor.answer(OpenDoor.rook(), BanditData.BIND)
	await t.step(4)
	t.check(OpenDoor.w.scene == "count", "and it ends")
	t.check(await _until(func(): return t.main.dialog.visible, 1300), "Thora wants a word")
	t.check(_hear("thora").text == DoorWords.T_SEEN, "about half a crate")
	OpenDoor.dawn("seen")
	_ready_()
	t.check(OpenDoor.families() == 1 and not OpenDoor.absent("hedda") and OpenDoor.absent("wilmot"), "one family comes back")


# ---------------------------------------------------------------- the deal

func _deal() -> void:
	await _asked()
	_pick(_hear("foe"), DoorWords.Q_LISTEN)
	_pick(_next(), DoorWords.Q_DEAL)
	Run.dialog_next = {}
	await t.step(2)


func _offer() -> void:
	await _night()
	await _deal()
	t.check(OpenDoor.dealt() and _d().rook == "deal", "you give him his nights")
	t.check(OpenDoor.rook().yielded == "" and OpenDoor.w.scene == "", "he goes back to his staple")
	P.position = OpenDoor.sq(DoorData.FIRES[1]) + Vector2(0, 90)
	await t.step(200)
	t.check(_theirs().all(func(e): return not e.aggro) and not Bandits.alarmed("pit"), "and the others let you walk by their fires")
	t.check(OpenDoor.now() == DoorWords.STEPS.deal, "Thora is waiting")
	await _to_rook()
	t.check(Run.talk_to == "night:rook", "he still has a word for you (%s)" % Run.talk_to)
	t.check(_hear("night:rook").text == DoorWords.R_WORK, "a short one")
	P.position = OpenDoor.sq(DoorData.GATE) + Vector2(40, 0)
	t.check(await _until(func(): return t.main.dialog.visible, 120), "back at the gate, she asks")
	t.check(t.main.dialog._text.text == DoorWords.T_WELL, "in one word")


## The same, said with the number keys, which cast your spells too: the 1 that says goodbye to him is no spell.
func _keys() -> void:
	await _night()
	await _to_rook()
	await t.tap("interact")
	await t.step(3)
	var cast := false
	for label in [DoorWords.Q_LISTEN, DoorWords.Q_DEAL, QuarryWords.Q_BYE]:
		var bs: Array = t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())
		var i := bs.find_custom(func(b): return b.text.ends_with(Quarry.T(label)))
		t.check(i >= 0, "you can say «%s»" % label)
		var was: String = t.main.dialog._text.text
		for k in 4: if t.main.dialog.visible and t.main.dialog._text.text == was:
			_number(i, true)
			for f in 12:
				await t.step(1)
				cast = cast or not Run.PR.is_empty()
			if t.main.dialog.visible: _number(i, false)
			await t.step(1)
	t.check(not t.main.dialog.visible and Input.is_action_pressed("cast_1"), "the talk is over, with the key still down")
	for f in 30:
		await t.step(1)
		cast = cast or not Run.PR.is_empty()
	t.check(not cast and OpenDoor.dealt() and not Bandits.alarmed("pit"), "and it casts nothing: the deal holds")
	_number(0, false)
	await t.step(2)
	_number(0, true)
	await t.step(3)
	t.check(not Run.PR.is_empty() or not OpenDoor.dealt(), "pressed again, it is a spell")
	_number(0, false)


func _number(i: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = (KEY_1 + i) as Key
	e.physical_keycode = e.keycode
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _lie() -> void:
	await _night()
	await _deal()
	var k0: float = Save.d.karma
	_pick(_hear("thora"), DoorWords.Q_LIE)
	t.check(_next().text == DoorWords.T_LIE, "she asks about the light")
	_pick(_next(), DoorWords.Q_LIE2)
	t.check(_next().text == DoorWords.T_LIE2, "and believes you")
	_pick(_next(), QuarryWords.Q_BYE)
	await t.step(3)
	_ready_()
	t.check(OpenDoor.end() == "deal" and Save.d.karma < k0 - 5, "it weighs on you (%.1f)" % (Save.d.karma - k0))
	t.check(OpenDoor.door() == "forced" and OpenDoor.families() == 0, "the door stays open, and nobody comes back to live there")
	t.check(Mates.people().size() == 8 and not OpenDoor.turned(), "for now, all eight are there")
	t.check(_hear("rook").is_empty() or OpenDoor.absent("rook"), "Rook is about his business")


func _truth() -> void:
	await _night()
	await _deal()
	P.position = OpenDoor.sq(DoorData.YOU)
	_pick(_hear("thora"), DoorWords.Q_TRUTH)
	_pick(_next(), DoorWords.Q_GO)
	await t.step(4)
	t.check(not _d().deal and OpenDoor.charging() and _d().seen, "you tell her, and Roald shouts")
	t.check(OpenDoor.rook().yielded == "" or OpenDoor.rook().yielded == "asking", "Rook hears it")
	t.check(not Bandits.is_friend(OpenDoor.who("east1")), "you are no friend of theirs any more")


## Three days after the lie.
func _turned() -> void:
	await _night("turned")
	await t.step(20)
	t.check(OpenDoor.turned() and _d().dead == ["ansel"], "they came up at night, and Ansel is dead (%s)" % str(_d().dead))
	t.check(Mates.by("ansel") == null and Mates.people().size() == 7, "seven are left")
	t.check(Mates.by("berit").position.distance_to(OpenDoor.sq(DoorData.BY_GRAVE)) < 60, "Berit is by his stones")
	t.check(not Run.zone.bad_step(OpenDoor.sq(DoorData.BY_GRAVE), 11), "where there is room")
	P.position = OpenDoor.sq(DoorData.GRAVES[0]) + Vector2(34, 22)
	await t.step(3)
	t.check(Run.talk_to == "night:grave:0", "you can read them (%s)" % Run.talk_to)
	OpenDoor.use(Run.talk_to)
	t.check(QuarryHomes.live._say.text == DoorWords.GRAVES.ansel, "with his name")
	t.check(Run.E.filter(func(e): return e.hp > 0 and e.trouble == "" and Heights.level(Run.zone, e.position) < .5).size() >= DoorData.LOOSE.size(), "what came out is still about in the pit")
	P.position = OpenDoor.sq(DoorData.HALF) + Vector2(0, 34)
	await t.step(3)
	t.check(Run.talk_to == "night:half", "your half is where he said (%s)" % Run.talk_to)
	OpenDoor.use(Run.talk_to)
	t.check(_d().half == "taken" and OpenDoor.near(P.position) != "night:half", "and you take it")
	t.check(DoorWords.AFTER.turned.berit.has(_hear("berit").text) and range(20).any(func(_k): return DoorWords.AFTER.turned.thora.has(_hear("thora").text)), "they say what happened")
	t.check(QuarryHomes.words("old") == DoorWords.LOOKS.old_dead, "there is one plate on the table")


# ---------------------------------------------------------------- coming back, going away

func _again() -> void:
	await _night()
	var e := OpenDoor.who("south2")
	P.position = e.position - Vector2.from_angle(e.rotation_face) * 44
	Bandits.choose(e, BanditData.BIND)
	await t.step(2)
	t.check(_d().out.has("south2"), "one of them is out of it")
	Save.save()
	P.position = Vector2(76, 56.4) * T
	Combat.hit_player(1e6, "earth", null, {"x": P.position.x + 30, "y": P.position.y})
	t.check(await _until(func(): return Run.mode == "dead" or P.hp > 0 and P.position.distance_to(OpenDoor.sq(DoorData.YOU)) < 90, 300), "you fall")
	t.check(await _until(func():
		if Run.mode == "dead": t.main.world.respawn()
		return Run.mode == "play" and P.hp > 0, 600), "and wake")
	await t.step(4)
	P = t.player()
	t.check(OpenDoor.night() and P.position.distance_to(OpenDoor.sq(DoorData.YOU)) < 90, "behind the barrier, that same night")
	var again := OpenDoor.who("south2")
	t.check(again != null and again.yielded == "tied", "the one you had tied is still tied")
	await t.step(60)
	t.check(Mates.people().size() == 8 and not OpenDoor.charging(), "the quarrymen are where they were")
	# seen, and you fall: they are waiting for you, up in arms, once you step out
	_d().seen = true
	t.main.world.enter_zone("quarry", OpenDoor.sq(DoorData.YOU))
	await t.step(10)
	t.check(not OpenDoor.charging(), "seen the time before, nothing starts until you step out")
	safe = true
	P = t.player()
	P.position = OpenDoor.sq(DoorData.GATE) + Vector2(-70, 60)
	t.check(await _until(func(): return OpenDoor.charging(), 60), "and then all of it does")


func _out() -> void:
	await _night()
	for ex in Run.zone.def.exits: t.check(OpenDoor.holds(ex) != "", "nobody leaves by %s" % ex.to)
	P.position = OpenDoor.w.adit + Vector2.from_angle(OpenDoor.w.down) * 10
	safe = true
	await t.step(30)
	t.check(Save.d.zone == "quarry", "not even into the mine")
	# loading a game in the middle of the night
	t.main.world.begin()
	await t.step(4)
	t.check(OpenDoor.night() and t.player().position.distance_to(OpenDoor.sq(DoorData.YOU)) < 90, "a game loaded that night begins at the barrier")


func _friends() -> void:
	await t.from_save("bandits-friend", "hub", Vector2(1500, 1268))
	OpenDoor.rehearse(t.main.world, "rook")
	await t.step(4)
	_ready_()
	t.check(Bandits.friendly("quarry"), "they like you")
	P.position = OpenDoor.sq(DoorData.FIRES[0]) + Vector2(60, 60)
	await t.step(200)
	t.check(not Bandits.alarmed("pit") and _theirs().all(func(e): return not e.aggro), "you walk in, and nobody stops you")
	await _to_rook()
	t.check(Run.talk_to == "night:rook", "Rook is one more of them (%s)" % Run.talk_to)
	var d := _hear("night:rook")
	t.check(d.text == DoorWords.R_FRIEND and d.options.size() == 4, "and knows who has sent you")
	# with one of his own looking on
	var r := OpenDoor.who("rounds")
	r.position = OpenDoor.rook().position + Vector2(40, 190)
	r.rotation_face = -PI / 2
	r.wits.face = -PI / 2
	r.wits.route = []
	r.hx = r.position.x
	r.hy = r.position.y
	await t.step(2)
	r.rotation_face = -PI / 2
	OpenDoor.answer(OpenDoor.rook(), BanditData.BIND)
	await t.step(3)
	t.check(Bandits.alarmed("pit"), "tie him up before his own, and they turn on you")


## Whoever walks the edge comes down the rope once there is an alarm.
func _edge() -> void:
	await _night("charge")
	safe = true
	P.position = Vector2(76, 58) * T
	var e := OpenDoor.who("edge")
	t.check(Heights.level(Run.zone, e.position) > .5, "one of them is up on the step")
	Bandits.alarm("pit")
	t.check(await _until(func(): return Heights.level(Run.zone, e.position) < .5 or e.hp <= 0, 1200), "with the alarm he comes down the rope")
	t.check(e.position.distance_to(OpenDoor.w.ladder[0]) < 260 or e.hp <= 0, "by the ladder")
	await t.step(130)
	t.check((e.aggro and not e.has_meta("climb")) or e.hp <= 0, "and goes for you like the rest")


## His way from the foot of the ladder to wherever you are.
func _round() -> void:
	await _night("charge")
	safe = true
	for o in _theirs(): if not o.role in ["edge", "rook"]: o.no_death = true; o.hp = 0
	for m in Mates.people(): m.mind = "gone"
	var e := OpenDoor.who("edge")
	for at in [[92.0, 47.0, 0, 0], [84.0, 57.0, 0, 0], [97.4, 45.4, 91.3, 62.0], [97.4, 45.4, 89.5, 60.5]]:
		P.position = Vector2(at[0], at[1]) * T
		e.position = OpenDoor.w.ladder[0] + OpenDoor.w.ladder[1] * (OpenDoor.w.ladder[2] + 26) if at[2] == 0 else Vector2(at[2], at[3]) * T
		Bandits.alarm("pit")
		e.aggro = true
		for k in 80:
			await t.step(30)
			P.hp = P.max
			P.position = Vector2(at[0], at[1]) * T
			if e.position.distance_to(P.position) < 200: break
		t.check(e.position.distance_to(P.position) < 200, "he gets to you at %s (%.1f, %.1f)" % [at, e.x / T, e.y / T])


# ---------------------------------------------------------------- the days after

func _after() -> void:
	for how in ["unseen", "seen", "deal"]:
		await _night(how)
		_d().dead = []
		t.main.world.enter_zone("quarry", OpenDoor.sq(DoorData.YOU))
		await t.step(3)
		for id in QuarryData.PEOPLE:
			var own: Array = DoorWords.AFTER[how].get(id, []) if id != "dunstan" or how == "deal" else DoorWords.D_ROOK.get(_d().rook, [])
			var said := {}
			for k in 24:
				var d := _hear(id)
				if d.size(): said[d.text] = 1
			t.check(own.size() > 0 and own.all(func(x): return said.has(x)) and said.size() > own.size(), "%s: %s has something new to say, and what they always say (%d)" % [how, id, said.size()])
		t.check((_hear("hedda").size() > 0 and DoorWords.HOMES.hedda.has(_hear("hedda").text)) or how == "deal", "%s: whoever came back talks" % how)
		t.check(QuarryHomes.words("dunstan") == DoorWords.LOOKS.dunstan_seen or how == "deal", "%s: Dunstan's hooks" % how)


## With people dead: their stones, their houses, and what the others say.
func _sad() -> void:
	await _night("seen")
	t.check(_d().dead == ["roald"] and Mates.by("roald") == null, "Roald didn't come up")
	t.check(Mates.people().size() == 7, "seven are left")
	var said := {}
	for k in 30: said[_hear("thora").text] = 1
	t.check(DoorWords.DEAD.thora.all(func(x): return said.has(x)), "Thora says it was she who told them")
	t.check(QuarryHomes.words("thora") == DoorWords.LOOKS.thora_dead, "one bed in her house is made")
	_d().dead = ["roald", "aila"]
	t.check(QuarryHomes.words("thora") == DoorWords.LOOKS.thora_two, "or two")
	_d().dead = ["ansel"]
	said = {}
	for k in 20: said[_hear("berit").text] = 1
	t.check(DoorWords.B_ALONE.all(func(x): return said.has(x)), "Berit puts out two plates")
	for i in DoorData.GRAVES.size(): t.check(not Run.zone.bad_step(OpenDoor.sq(DoorData.GRAVES[i]) + Vector2(0, 34), 10) or not Run.zone.bad_step(OpenDoor.sq(DoorData.GRAVES[i]) + Vector2(34, 0), 10), "you can stand by the stones (%d)" % i)


## The people page, the journal and the rumour go along with it.
func _ways() -> void:
	await _night("unseen")
	People.add("thora", "door_unseen")
	t.check(PeopleData.LOG.has("door_unseen"), "the journal's thread has its lines")
	t.check(Rumours.settled("staples"), "and the rumour is settled")


func _panel() -> void:
	for what in ["dunstan", "night", "rook", "charge", "unseen", "seen", "deal", "turned"]:
		await _night(what)
		var want: String = {"dunstan": "", "night": "night", "rook": "night", "charge": "night"}.get(what, "done")
		t.check(Save.d.zone == "quarry" and OpenDoor.state() == want, "%s: as it should be (%s)" % [what, OpenDoor.state()])
		t.check(not Run.zone.bad_step(P.position, 11), "%s: you have room" % what)


# ---------------------------------------------------------------- measures

## Somebody who only knows to keep out of the light: from the step to Rook's back, how long it takes and whether they are seen.
func _sneak() -> void:
	for from in [["north", [83.0, 37.6]], ["west", [56.4, 47.0]], ["south", [84.0, 72.6]]]:
		await _night()
		P.position = OpenDoor.sq(from[1])
		Sight._was = Vector2.INF
		var goal := func() -> Vector2: return OpenDoor.rook().position + Vector2(-8, 44)
		var secs := 0.0
		var top := 0.0
		var wait := 0.0
		while secs < 100 and Run.talk_to != "behind" and not Bandits.alarmed("pit"):
			secs += .1
			for e in _theirs(): top = maxf(top, e.wits.get("sure", 0.0))
			t.main.world.test_input = {"move": _step(goal.call())}
			if t.main.world.test_input.move == Vector2.ZERO: wait += .1
			await t.step(6)
		t.main.world.test_input = {}
		print("   from the %s: %s in %.0f s (%.0f of them waiting); the surest anybody got: %.2f" % [from[0], "at his back" if Run.talk_to == "behind" else "SEEN" if Bandits.alarmed("pit") else "not there", secs, wait, top])


## The way with the least light, a second and a half ahead, among a few; standing still counts as one.
var _plan := []
var _planned := -9.0
func _step(goal: Vector2) -> Vector2:
	if Run.time - _planned > .5 or Run.time < _planned:
		_planned = Run.time
		_plan = _path(P.position, goal)
	while _plan.size() > 1 and P.position.distance_to(_plan[0]) < 26: _plan.pop_front()
	if _plan.is_empty(): return Vector2.ZERO
	# (somebody's lantern on the next stretch: wait where you are, if it is dark there)
	var here := Sight.lit(P.position)
	var there: float = Sight.lit(P.position + (_plan[0] - P.position).limit_length(70))
	if there > maxf(SightData.LIT, here + .02) and P.position.distance_to(goal) > 210: return Vector2.ZERO
	return (_plan[0] - P.position).normalized()


func _path(from: Vector2, to: Vector2, shy := true) -> Array:
	var S := 40.0
	var a := AStar2D.new()
	var id := {}
	var n := 0
	var c0 := Vector2i(((from + to) / 2 / S).round())
	var R := int(from.distance_to(to) / S / 2) + 9
	for x in range(c0.x - R, c0.x + R + 1): for y in range(c0.y - R, c0.y + R + 1):
		var p := Vector2(x, y) * S
		if Run.zone.bad_step(p, 13): continue
		if Heights.level(Run.zone, p) > .5 and not shy: continue
		var k := Sight.lit(p) if shy and p.distance_to(to) > 150 else 0.0
		var near := 1.0
		if shy: for e in _theirs(): if e.role != "rook" and e.position.distance_to(p) < 120: near += 6
		a.add_point(n, p, 1 + k * 30 + near)
		id[Vector2i(x, y)] = n
		n += 1
	for c in id: for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
		if id.has(c + d): a.connect_points(id[c], id[c + d])
	if n == 0: return []
	return Array(a.get_point_path(a.get_closest_point(from), a.get_closest_point(to))).slice(1)


## The charge with you standing by, doing nothing: who falls and how it ends (a measure, not a rule).
func _alone() -> void:
	await _stand(Vector2(86.0, 53.4) * T)
func _aside() -> void:
	await _stand(Vector2(97.4, 45.4) * T)
func _stand(at: Vector2) -> void:
	await _night("charge")
	safe = true
	P.position = at
	Bandits.alarm("pit")
	var secs := 0
	while secs < 60 and OpenDoor.w.scene == "":
		await t.step(60)
		P.hp = P.max
		P.position = at
		secs += 1
		if secs % 4 == 0: print("   %d s: %d of theirs fighting; ours: %s" % [secs, _theirs().filter(func(e): return e.hp > 0 and e.yielded == "").size(), ", ".join(Mates.people().map(func(m): return "%s %s" % [m.id, m.mind if m.mind in ["down", "gone"] else str(roundi(m.hp))]))])
		if _theirs().filter(func(e): return e.hp > 0 and e.yielded == "" and e.role != "rook").is_empty(): break
	print("   left: ", _theirs().filter(func(e): return e.hp > 0 and e.yielded == "").map(func(e): return e.role), " dead: ", _d().dead)


## The same with somebody of sorts playing: they run to meet ours, throw what they have at whoever is nearest, and either go to
## those who fall or don't. How many fall, how many die, and what is left of them.
func _helper() -> void:
	await _plays(true)
func _selfish() -> void:
	await _plays(false)
## (somebody who comes to the quarry early)
const WEAK := {"lvl": 5, "levels": {"fire": 7, "orb": 7, "earth": 4, "lance": 4, "steel": 2, "shield": 2, "lightning": 1, "nova": 2}}
func _weak_helps() -> void:
	await _plays(true, WEAK)
func _weak_not() -> void:
	await _plays(false, WEAK)
func _plays(helps: bool, who := {}) -> void:
	await _night("charge", who)
	P.position = Vector2(76.4, 43.0) * T
	Bandits.alarm("pit")
	var secs := 0.0
	var low := 1.0
	var falls := {}
	var tied := 0
	var died := 0
	while secs < 80 and OpenDoor.w.scene == "":
		await t.step(3)
		secs += .05
		if P.hp <= P.max * .02 or Run.mode == "dead":
			died += 1
			Run.mode = "play"
			P.hp = P.max
		low = minf(low, P.hp / P.max)
		for m in OpenDoor.calls(): falls[m.id] = maxf(falls.get(m.id, 0.0), snappedf(m.bled, .1))
		var foes := _theirs().filter(func(e): return e.hp > 0 and e.yielded == "" and e.aggro and e.role != "rook")
		if _theirs().filter(func(e): return e.hp > 0 and e.yielded == "" and e.role != "rook").is_empty(): break
		foes.sort_custom(func(a, b): return a.position.distance_to(P.position) < b.position.distance_to(P.position))
		var near: Enemy = foes[0] if foes.size() else null
		var d := near.position.distance_to(P.position) if near else INF
		var ours := Mates.people().filter(func(m): return m.standing() and m.id != "berit" and m.position.distance_to(P.position) < 330).size()
		var move := Vector2.ZERO
		var down := OpenDoor.calls()
		if helps and down.size():
			down.sort_custom(func(a, b): return a.position.distance_to(P.position) < b.position.distance_to(P.position))
			if down[0].position.distance_to(P.position) > 36: move = _toward(down[0].position)
		elif ours < 2: move = _toward(Vector2(93.6, 44.4) * T)
		elif d < 130: move = (P.position - near.position).normalized()
		elif d > 300 and d < INF: move = _toward(near.position)
		var dash := false
		for q in Run.TE: if q.get("team", "enemy") == "enemy" and q.t < .3 and Vector2(q.x, q.y).distance_to(P.position) < 90: dash = true
		var go := d < 380
		t.main.world.test_input = {"move": move, "run": move != Vector2.ZERO and d > 200, "dash": dash, "aim": near.position if near else P.position + Vector2(100, 0), "slots": [go, go and fmod(secs, 1.0) < .5, go and d < 160, false]}
	t.main.world.test_input = {}
	print("   %s: %.0f s; fell: %s; dead: %s; you went down %d times, at least %d%% left; theirs left: %s; given up: %d" % ["helps" if helps else "doesn't", secs, falls, _d().dead, died, low * 100,
		_theirs().filter(func(e): return e.hp > 0 and e.yielded == "").map(func(e): return e.role), _theirs().filter(func(e): return e.yielded in ["asking", "tied"]).size()])


func _toward(p: Vector2) -> Vector2:
	var way := _path(P.position, p, false)
	return (way[0] - P.position).normalized() if way.size() else (p - P.position).normalized()


## What the night costs: how many frames a second with nothing to hold them back, at night and by day, and what takes the time.
func _speed() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var places := [["the gate", [104.4, 37.4]], ["the ramp", [97.6, 42.4]], ["between fires", [77.4, 50.4]], ["Rook's corner", [71.2, 41.4]]]
	var fps := {}
	for what in ["rook", "unseen"]:
		await _night(what)
		for q in places:
			P.position = OpenDoor.sq(q[1])
			Bandits.quiet("pit")
			await t.step(12)
			var f0 := Engine.get_process_frames()
			var t0 := Time.get_ticks_msec()
			for k in 60:
				P.hp = P.max
				await t.step(1)
			var n := (Engine.get_process_frames() - f0) * 1000.0 / (Time.get_ticks_msec() - t0)
			fps[q[0]] = fps.get(q[0], []) + [n]
			if what == "rook": _costs(q[0])
	for k in fps: print("   %s: %.0f frames a second at night, %.0f by day" % [k, fps[k][0], fps[k][1]])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)


func _costs(where: String) -> void:
	var night: Night = Run.zone.get_node("NightLight")
	var out := []
	var time := func(name: String, n: int, what: Callable) -> void:
		var t0 := Time.get_ticks_usec()
		for i in n: what.call()
		out.append("%s %.0f" % [name, (Time.get_ticks_usec() - t0) / float(n)])
	time.call("lights", 20, func(): Sight.lights())
	time.call("lit", 20, func(): Sight.lit(P.position))
	var them := _theirs()
	time.call("eyes of all", 10, func(): for e in them: Sight.sees(e, P.position, .5))
	time.call("level", 100, func(): Heights.level(Run.zone, P.position))
	time.call("line", 20, func(): Sight.clear_line(OpenDoor.rook().position, P.position))
	time.call("fans", 5, func():
		for l in Sight.lights(): if night._box.grow(l[1]).has_point(l[0]): night._fan(l[0], l[1], (l[3] if l[3] != null else 0.0) - (l[5] if l.size() > 5 else 0.0), (l[3] if l[3] != null else TAU) + (l[5] if l.size() > 5 else 0.0), .07 if l.size() > 5 else .055))
	time.call("glimmers", 20, func(): OpenDoor.glimmers())
	print("   at %s (µs): %s" % [where, ", ".join(out)])

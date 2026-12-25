extends RefCounted
## v0.65: the outlaws. A camp in Greystone Quarry, people who fight with blows and arrows (no magic to learn from them),
## who may yield; the three answers and what each does to your karma and word; a broken camp stays empty; outlaws who
## like you leave you alone.
## Run one part alone: node tools/godot/test.mjs bandits <part>

const PARTS := ["camp", "fight", "yield", "broken", "friend", "marsh"]
const CAMP := Vector2(1411, 3331)
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			Run.fixed_random = -1
			await call("_" + part)


func _camp_people() -> Array: return Run.E.filter(func(e): return e.camp == "quarry")


func _camp() -> void:
	await t.from_save("bandits", "quarry", CAMP + Vector2(0, 900))
	await t.step(5)
	var c := _camp_people()
	t.check(c.size() == 5, "a camp of five where the quarry's eighth pack was (%d)" % c.size())
	t.check(c.any(func(e): return e.def.id == "chief" and e.tier == "elite"), "led by its chief")
	t.check(not Run.E.any(func(e): return e.def.id == "spiker" and e.position.distance_to(CAMP) < 150), "no creatures there")
	var camp: Node = main.world.zone.get_node_or_null("Camp")
	t.check(camp != null and camp.get_child(0).texture.resource_path.ends_with("camp-quarry-live.png"), "their camp stands there: tents, a fire, stolen crates")
	var data := Bandits.scene("quarry")
	var tent: Dictionary = data.stages.live.solids.filter(func(o): return o.what.contains("tent"))[0]
	t.check(main.world.zone.bad_step(Bandits.spot(CAMP, data, {"x": tent.x + tent.w / 2, "y": tent.y + tent.h / 2}), 4), "and its tents are solid")
	var chief: Enemy = c.filter(func(e): return e.def.id == "chief")[0]
	var sentry: Enemy = c.filter(func(e): return e.role == "watch")[0]
	t.check(chief.position.distance_to(CAMP) < 110, "the chief sits by the fire")
	var entry := Vector2(WorldData.ZONES.quarry.spawn[0], WorldData.ZONES.quarry.spawn[1])
	t.check(sentry.position.distance_to(CAMP) > 150 and sentry.position.distance_to(entry) < chief.position.distance_to(entry), "a sentry keeps watch at the way in")
	var far := 0.0
	for a in c:
		for b in c: far = maxf(far, a.position.distance_to(b.position))
	t.check(far > 300, "spread through the camp, not in a heap (%d apart at most)" % far)
	# the whole camp in view (then, as if nobody had noticed)
	var spots: Array = c.map(func(e): return e.position)
	Run.P.position = CAMP + Vector2(0, 60)
	await t.step(12)
	await t.shot("v0653-camp.png")
	Run.P.position = CAMP + (entry - CAMP).normalized() * 900
	for i in c.size():
		c[i].aggro = false
		c[i].say_text = ""
		c[i].position = spots[i]
	Bandits._alarm.quarry = -1.0
	await t.step(5)
	# walk up: the sentry sees you first, then the rest come
	Run.P.position = sentry.position + (sentry.position - CAMP).normalized() * 300
	var n := 0
	while not sentry.aggro and n < 200:
		await t.step(2)
		n += 2
	t.check(sentry.aggro and not chief.aggro, "the sentry sees you first and shouts")
	await t.step(100)
	t.check(chief.aggro, "and the whole camp comes")
	var shout: Array = c.map(func(e): return e.say_text).filter(func(x): return x != "")
	t.check(shout.size() == 1 and shout[0] in BanditData.AMBUSH_LINES.map(func(l): return tr(l)), "out on the road you are someone to rob, not an intruder (%s)" % [shout])


func _fight() -> void:
	await t.from_save("bandits", "quarry", CAMP + Vector2(-120, 0))
	Bandits.alarm("quarry")      # (whoever has their back to you doesn't notice you: v0.118)
	var mx0 := JSON.stringify(Save.d.get("xp", {}))
	var hp0: float = Run.P.hp
	var shot := false
	var n := 0
	while n < 400 and not shot:
		shot = Run.TE.any(func(x): return x.form == "shot")
		await t.step(2)
		n += 2
	t.check(shot, "the archer draws along a line before loosing")
	await t.shot("v065-fight.png")
	await t.step(200)
	t.check(Run.P.hp < hp0, "blows and arrows hurt (%d of %d)" % [Run.P.hp, hp0])
	t.check(JSON.stringify(Save.d.get("xp", {})) == mx0, "and teach no magic")


func _yield() -> void:
	await t.from_save("bandits", "quarry", CAMP + Vector2(0, 700))
	Run.fixed_random = .1  # every roll yields
	var c := _camp_people()
	var b: Enemy = c.filter(func(e): return e.def.id == "bandit")[0]
	Run.P.position = b.position + Vector2(-250, 0)
	b.hp = b.max * .2
	await t.step(3)
	t.check(b.yielded == "asking", "below a third of their health, a bandit yields")
	t.check(Combat.deal(b, 50, Color.WHITE, true) == 0, "your magic doesn't touch someone who yields")
	Run.P.position = b.position + Vector2(-40, 0)
	await t.step(3)
	t.check(Run.talk_to == "foe", "go to them to decide")
	main.dialog.open("foe")
	await t.step(30)
	t.check(main.dialog._theirs.texture != null, "they face you in the dialogue, with their portrait")
	await t.shot("v065-yield.png")
	main.dialog.close()
	var k0 := Karma.value()
	var w0: int = Save.d.get("word", []).size()
	Bandits.choose(b, BanditData.SPARE)
	t.check(Karma.value() > k0 and Save.d.word.size() == w0 + 1 and Save.d.word[-1].f == "outlaws", "let go: lighter karma, word among the outlaws")
	await t.step(120)
	t.check(not Run.E.has(b), "and they slip away")
	# hand one in
	var th: Enemy = c.filter(func(e): return e.def.id == "thug")[0]
	th.hp = th.max * .2
	await t.step(3)
	var kills: int = Save.d.kills
	Bandits.choose(th, BanditData.BIND)
	t.check(th.yielded == "tied" and Save.d.kills == kills + 1, "tied up for the guards, and counted")
	# finish one
	var ar: Enemy = c.filter(func(e): return e.def.id == "bandit_archer")[0]
	ar.hp = ar.max * .2
	await t.step(3)
	k0 = Karma.value()
	Bandits.choose(ar, BanditData.FINISH)
	await t.step(2)
	t.check(Karma.value() < k0 and Save.d.word[-1].get("a", false), "finish them: darker, and word nobody welcomes")
	t.check(Karma.tally("quarry").bad > 0, "the folk of the roads take it badly too")


func _broken() -> void:
	await t.from_save("bandits", "quarry", CAMP + Vector2(0, 700))
	for e in _camp_people(): e.hp = 0
	await t.step(3)
	t.check(Bandits.broken("quarry"), "the camp is broken")
	t.check(Karma.tally("quarry").good > 0, "and the folk welcome the word of it")
	main.world.enter_zone("quarry", CAMP + Vector2(0, 700))
	await t.step(3)
	t.check(_camp_people().is_empty(), "it stays empty")
	await t.step(20)
	t.check(main.world.zone.get_node("Camp").get_child(0).texture.resource_path.ends_with("camp-quarry-broken.png"), "a fallen tent, a cold fire")
	Run.P.position = CAMP + Vector2(0, 150)
	await t.step(40)
	await t.shot("v0651-broken.png")
	Save.d.played += BanditData.BROKEN_DAYS * KarmaData.DAY + 1
	main.world.enter_zone("quarry", CAMP + Vector2(0, 700))
	await t.step(3)
	t.check(_camp_people().size() == 5, "days later, others have moved in")


func _friend() -> void:
	await t.from_save("bandits-friend", "quarry", CAMP + Vector2(-110, 0))
	var hp0: float = Run.P.hp
	await t.step(150)
	t.check(Bandits.friendly("quarry"), "the outlaws here like you")
	t.check(Run.P.hp == hp0 and not _camp_people().any(func(e): return e.aggro), "they leave you alone")
	await t.shot("v065-friend.png")
	Combat.deal(_camp_people()[1], 5, Color.WHITE, true)
	var n := 0
	while Run.P.hp >= hp0 and n < 360:
		await t.step(2)
		n += 2
	t.check(Run.P.hp < hp0, "until you strike one")


## The reed camp, by day (v0.118): the one who hides behind the tents doesn't notice you until it has to, and nobody does from behind.
func _marsh() -> void:
	await t.from_save("bandits", "marsh", Vector2(2976, 4608))
	var at: Vector2 = Bandits.camp_at("marsh")
	var c: Array = Run.E.filter(func(e): return e.camp == "marsh")
	t.check(c.size() == 5 and c.all(func(e): return not e.wits.is_empty()), "five in the reeds, who see like anybody (%d)" % c.size())
	var who := func(id: String) -> Enemy: return c.filter(func(e): return e.def.id == id)[0]
	var hidden: Enemy = who.call("assassin")
	var robe: Enemy = who.call("cultist")
	t.check(hidden.hidden_t >= 0 and robe.def.attacks.all(func(a): return a.el == "water"), "one of them hidden, one with the water's magic")
	# from behind, walking, right up to the one who hides
	Run.P.position = hidden.position - Vector2.from_angle(hidden.rotation_face) * 200
	await t.step(20)
	t.check(not hidden.aggro and Sight.back_to(Run.P.position) == null, "nobody notices you behind them, and you don't take somebody you can't see")
	# the alarm, and all of them come
	Run.P.position = at + Vector2(-40, 90)
	Bandits.alarm("marsh")
	var n := 0
	while n < 600 and not (hidden.hidden_t < 0 and c.all(func(e): return e.aggro)):
		await t.step(2)
		Run.P.hp = Run.P.max
		n += 2
	t.check(c.all(func(e): return e.aggro), "with the alarm all five come")
	t.check(hidden.hidden_t < 0, "and the hidden one shows itself, near you")

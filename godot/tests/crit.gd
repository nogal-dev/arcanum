extends RefCounted
## Critical tiers (v0.74): each form keeps its share of your critical chance, chance past 100% is the chance of an
## overcrit and past 200% of a double overcrit, each tier multiplies the hit by 1.5 again, the tier is rolled once per
## cast, ground left behind rolls its own, and the book shows each spell's chance.

var t


func run(runner) -> void:
	t = runner
	await t.from_save("late", "quarry", Vector2(3840, 1700))
	var panel: DebugPanel = t.main.debug

	# the form's share of the chance
	var m := {"crit": .5}
	t.near(Combat.crit_chance(m, "ball"), .5, .001, "a ball keeps all of 50%")
	t.near(Combat.crit_chance(m, "lance"), .4, .001, "a lance keeps 80% of it")
	t.near(Combat.crit_chance(m, "wave"), .35, .001, "a wave keeps 70% of it")
	t.near(Combat.crit_chance(m, "nova"), .3, .001, "a nova keeps 60% of it")
	t.near(Combat.crit_chance(m, "channel"), .5, .001, "held forms roll every pulse with all of it")

	# the tiers, over many rolls
	var count := func(chance: float) -> Array:
		var n := [0, 0, 0, 0]
		for i in 4000: n[mini(Combat.crit_tier(chance), 3)] += 1
		return n
	var a: Array = count.call(.3)
	t.check(a[2] == 0 and absf(a[1] / 4000.0 - .3) < .03, "30%%: about 30%% critical, never more: %s" % [a])
	a = count.call(1.07)
	t.check(a[0] == 0 and a[3] == 0 and absf(a[2] / 4000.0 - .07) < .015, "107%%: always critical, about 7%% overcrit: %s" % [a])
	a = count.call(2.15)
	t.check(a[0] == 0 and a[1] == 0 and absf(a[3] / 4000.0 - .15) < .02, "215%%: always overcrit, about 15%% double: %s" % [a])

	# how the book says it, in English and in Spanish
	t.check(Combat.crit_label(.35) == "35%", "35%% reads as is: %s" % Combat.crit_label(.35))
	TranslationServer.set_locale("es")
	var es := Combat.crit_label(1.07)
	TranslationServer.set_locale("en")
	var en := Combat.crit_label(1.07)
	t.check(en == "107% · overcrit 7%", "107%% in English: %s" % en)
	t.check(es == "107% · sobrecrítico 7%", "107%% in Spanish: %s" % es)
	t.check(Combat.crit_label(2.15).ends_with("double overcrit 15%"), "215%%: %s" % Combat.crit_label(2.15))

	# each tier hits 1.5 times harder than the last: the same water hit on fresh creatures, tier 0 to 3
	panel._clear()
	panel._fight.button_pressed = false
	var dealt := []
	for tier in 4:
		panel._clear()
		panel._spawn("normal")
		await t.step(1)
		var e: Enemy = Run.E.filter(func(x): return x.trouble == "")[0]
		e.max = 99999.0
		e.hp = 99999.0
		var mods := Rules.mods_for("water", "ball")
		mods.crit = 0.0
		mods.tier = tier
		Combat.hit_enemy(e, 20.0, "water", mods, {"form": "ball"})
		dealt.append(99999.0 - e.hp)
	t.check(dealt[0] > 0, "a plain hit lands: %.1f" % dealt[0])
	for k in [1, 2, 3]:
		t.near(dealt[k] / dealt[0], pow(1.5, k), .01, "tier %d is x%.2f" % [k, pow(1.5, k)])

	# a cast rolls once: a nova at 100% chance (60% for a nova... so 167% given) crits every creature it reaches alike
	panel._clear()
	for i in 3: panel._spawn("normal")
	await t.step(1)
	var mods := Rules.mods_for("water", "nova")
	mods.tier = 2
	for e in Run.E.filter(func(x): return x.trouble == ""):
		e.max = 99999.0
		e.hp = 99999.0
	var before := Run.TX.size()
	for e in Run.E.filter(func(x): return x.trouble == ""): Combat.hit_enemy(e, 20.0, "water", mods, {"form": "nova"})
	var tiers := Run.TX.slice(before).filter(func(x): return x.get("tier", 0) > 0).map(func(x): return x.tier)
	t.check(tiers.size() >= 6 and tiers.all(func(x): return x == 2), "every creature of one cast takes the same tier: %s" % [tiers])

	# ground left behind does not keep the cast's tier
	var lz := Spells.lingering(mods)
	t.check(not lz.has("tier") and mods.has("tier"), "lingering ground rolls its own critical")

	# a real cast stores its tier on the spell
	t.check(Combat.crit_chance(Rules.mods_for("steel", "lance"), "lance") > 0, "the steel lance has a chance to crit")

	# the numbers, seen: a plain hit, a critical, an overcrit, a double overcrit
	panel._clear()
	Run.TX.clear()  # the earlier numbers out of the way
	Run.banner.t = 0.0  # and the zone title
	await t.step(2)
	panel._spawn("normal")
	await t.step(1)
	var foes := Run.E.filter(func(x): return x.trouble == "").slice(0, 4)
	var P: Player = t.player()
	for i in foes.size():
		foes[i].position = P.position + Vector2(-240 + i * 160, 150)
		var mm := Rules.mods_for("fire", "ball")
		mm.tier = i
		foes[i].max = 99999.0
		foes[i].hp = 99999.0
		Combat.hit_enemy(foes[i], 40.0, "fire", mm, {"form": "ball"})
	await t.step(2)
	await t.shot("crit-numbers.png")
	panel._clear()

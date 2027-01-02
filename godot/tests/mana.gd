extends "res://tests/armours.gd"
## What mana there is to spend, for balancing: node tools/godot/test.mjs mana
## The most mana and the fastest it comes back by itself (no potions, no wells, nothing that needs a blow), at the levels that matter, and how long an armour lasts on it. It only checks that the numbers in docs/mana.md still hold.


func run(runner) -> void:
	t = runner
	await _open()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 0.0
	# level, tree, mastery of everything
	for c in [["new game", 1, false, 0], ["a few hours", 8, true, 8], ["every quest built", 17, true, 15], ["and its creatures", 22, true, 20], ["everything designed", 32, true, 40]]:
		Save.d.lvl = c[1]
		Save.d.nodes = ["focus", "flow", "efficient", "overflow", "evade", "resolve"] if c[2] else []
		for id in Magic.ALL_IDS: Save.d.xp[id] = Rules.xp_for_level(id, mini(c[3], Magic.deep_max(id))) if c[3] > 0 else 0.0
		for id in Magic.ALL_IDS: if not Save.d.seen.has(id): Save.d.seen.append(id)
		Save.d.picks = {}
		Rules.invalidate()
		_cheap()
		var P: Player = t.player()
		P.max_mana = Rules.max_mana()
		var back: float = P.mana_back()
		var less: float = Rules.mods_for("fire", "armour").mana
		var drain: float = MagicData.FORM_BASE.armour.mana * maxf(.2, 1 + less)
		print("MANA %s | level %d | mana %.0f | back %.1f/s (insight %d, +%.0f%%) | cost %+.0f%% | armour %.2f/s, %.0f s of it, %.0f s to fill | light %.0f s" % [c[0], c[1], P.max_mana, back, Rules.insight_level(), 100 * (Rules.char_stat("manaRegen") + Rules.insight_bonus("manaRegen")), less * 100, drain, P.max_mana / drain, P.max_mana / back, P.max_mana / (drain * .75)])
		for f in ["orb", "channel", "beam"]:
			var b: Dictionary = MagicData.FORM_BASE[f]
			var m := Rules.mods_for("fire", f)
			print("MANA    %s: %.1f a second" % [f, b.mana * maxf(.2, 1 + m.mana) / (b.cd / (1 + m.cdr) if b.cd > 0 else 1.0)])
	t.check(Rules.insight_level() == 172 and is_equal_approx(t.player().max_mana, 234.0), "the most there is today: insight 172 and 234 mana at level 32 (docs/mana.md)")


## Every choice that makes fire and the armour cheaper, taken.
func _cheap() -> void:
	for id in ["fire", "armour", "beam", "orb", "channel"]:
		for L in Magic.choice_levels(id):
			var o := Magic.options(id, L)
			for i in o.size(): if o[i].stat == "mana": Save.d.picks["%s:%d" % [id, L]] = i
	Rules.invalidate()

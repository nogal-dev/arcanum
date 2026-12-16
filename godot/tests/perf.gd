extends RefCounted
## How long the rule helpers take (they run many times a frame).

func run(t) -> void:
	await t.new_game("quarry")
	for id in Magic.ALL_IDS: Save.d.xp[id] = Rules.xp_for_level(id, 30) + 1
	for id in Magic.ALL_IDS:
		for m in Magic.def(id).miles: Save.d.picks["%s:m%d" % [id, m[0]]] = 0
	Rules.invalidate()
	var cases := {
		"level_of": func(): Rules.level_of("fire"),
		"unlocked": func(): Rules.unlocked("steam"),
		"mile": func(): Rules.mile("fire", "Inferno"),
		"merged": func(): Rules.merged("ball", 14),
		"char_stat": func(): Rules.char_stat("dmg"),
		"mods_for": func(): Rules.mods_for("fire", "channel"),
		"slot_infusion": func(): Rules.slot_infusion(0),
		"gain": func(): Rules.gain("fire", .01),
		"insight_bonus": func(): Rules.insight_bonus("dmg"),
		"landmark": func(): Rules.landmark("harmony"),
	}
	for k in cases:
		var t0 := Time.get_ticks_usec()
		for i in 1000: cases[k].call()
		print("   %s: %.1f µs" % [k, (Time.get_ticks_usec() - t0) / 1000.0])

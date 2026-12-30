extends "res://tests/channels.gd"
## The Inversion rune by spell (RuneData.FLIP): node tools/godot/test.mjs flip <part>
## table: nothing missing, nor over the top, nor too little to notice; lance, chain, channel: how long each takes with it and without; book: what it says.
const PARTS_HERE := ["table", "lance", "chain", "channel", "book"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS_HERE)
	for part in PARTS_HERE:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_f_" + part)


func _els() -> Array: return RuneData.FLIP.lance.keys()

## With the rune's own factor on it, or plain.
func _mods(el: String, form: String, on: bool) -> Dictionary:
	var m := _plain().duplicate(true)
	m.flip = Runes.pace(el, form) if on else 1.0
	m.speed = m.flip - 1
	return m


func _f_table() -> void:
	for form in RuneData.FLIP:
		for el in MagicData.ELS + MagicData.LATE:
			var f: float = RuneData.FLIP[form].get(el, 0.0)
			t.check(f >= RuneData.FLIP_MOST[0] and f <= RuneData.FLIP_MOST[1], "%s %s within the limits (%.2f)" % [el, form, f])
			if form != "orb": t.check(f <= .85 or f >= 1.2, "%s %s is noticed (%.2f)" % [el, form, f])


func _f_lance() -> void:
	await _open()
	for el in _els():
		var took := []
		for on in [false, true]:
			_clean()
			await t.step(2)
			_doll(Vector2(150, 0))
			_doll(Vector2(260, 0))
			await t.step(1)
			Lances.open(el, 0.0, 0.0, LanceData.LONG, LanceData.HALF, 13.0, _mods(el, "lance", on), 1.0, 500.0)
			var w: Dictionary = Run.LANCES[-1]
			var n := 0
			while w.ended < 0 and Run.LANCES.any(func(o): return is_same(o, w)) and n < 300:
				await t.step(1)
				n += 1
			took.append(w.ended)
			for i in 100:
				if el != "lightning" or w.s.has("met"): break
				await t.step(1)
			if el == "lightning": t.check(w.s.has("met"), "lightning's two still crash into one another")
		var from: float = .25 if el == "sand" else 0.0
		var f := (float(took[0]) - from) / maxf(.01, float(took[1]) - from)
		t.check(took[1] > 0 and absf(f / Runes.pace(el, "lance") - 1) < .2, "%s lance: %.2f s, and %.2f with the rune (%.2f, should be %.2f)" % [el, took[0], took[1], f, Runes.pace(el, "lance")])


func _f_chain() -> void:
	await _open()
	for el in _els():
		var took := []
		for on in [false, true]:
			_clean()
			for w in Run.LINKS.duplicate(): w.ended = 0.0
			Run.LINKS.clear()
			await t.step(2)
			var row := [_doll(Vector2(110, 0)), _doll(Vector2(220, 40)), _doll(Vector2(330, 0))]
			await t.step(1)
			var to: Vector2 = row[0].position
			Chains.open(el, 13.0, _mods(el, "chain", on), to)
			var n := 0
			while (row[0].hp >= row[0].max if el == "plant" else row.any(func(e): return e.hp >= e.max)) and n < 400:
				await t.step(1)
				n += 1
			took.append(n)
		t.check(took[1] < 400 and (took[1] < took[0]) == (Runes.pace(el, "chain") > 1), "%s chain: there in %d frames, and %d with the rune (x%.2f)" % [el, took[0], took[1], Runes.pace(el, "chain")])


func _f_channel() -> void:
	await _open()
	# (what each of them is measured by, once it gets there)
	var there := {
		"fire": func(w): return Channels.shut(w) > .9, "water": func(w): return Channels.open(w) > .9, "earth": func(w): return w.s.there,
		"wind": func(w): return w.s.tip.distance_to(w.o) > 170, "lightning": func(w): return w.s.on.size() >= 3, "steel": func(w): return w.s.through >= 0,
		"plant": func(w): return w.s.net.size() >= 2, "frost": func(w): return not w.s.ice.is_empty(), "sand": func(w): return w.s.tip.distance_to(w.o) > 170,
		"steam": func(w): return w.s.push >= 1, "light": func(w): return w.R >= w.full, "dark": func(_w): return not Run.SHADES.is_empty()}
	for el in there:
		var took := []
		for on in [false, true]:
			_clean()
			Run.SHADES.clear()
			await t.step(3)
			var row := [] if el in ["wind", "sand", "steam", "light"] else [_doll(Vector2(95 if el == "steel" else 150, 0)), _doll(Vector2(170, 75)), _doll(Vector2(170, -75))]
			await t.step(2)
			var at: Vector2 = t.player().position
			var pin := _pin(row)
			var n := 0
			var w := {}
			while n < 420:
				w = await _keep(el, Vector2(200 if row.is_empty() else 95 if el == "steel" else 150, 0), 1, func(i): pin.call(i); t.player().position = at, _mods(el, "channel", on))
				n += 1
				if there[el].call(w): break
			took.append(n)
		t.check(took[1] < 420 and took[0] < 420 and (took[1] < took[0]) == (Runes.pace(el, "channel") > 1), "%s channel: %d frames, and %d with the rune (x%.2f)" % [el, took[0], took[1], Runes.pace(el, "channel")])


func _f_book() -> void:
	for q in [["fire", "lance"], ["steam", "lance"], ["fire", "channel"], ["earth", "wave"]]: print("    %s %s: %s" % [q[0], q[1], Runes.pace_text(q[0], q[1])])
	t.check("120" in Runes.pace_text("fire", "lance") and "60" in Runes.pace_text("steam", "lance"), "it says how much")

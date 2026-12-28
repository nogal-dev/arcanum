class_name Natures
## Common creatures and guardians are made of something, and your magic shows on them (docs/naturalezas.md, numbers and
## table in data/nature_data.gd): water puts out what an ember creature was preparing, earth cracks ice, and a creature's
## own element only stirs it up. Set off by hits that leave their status, as combos are, and written in the bestiary for
## every creature of that nature the first time you see it.

## Off for the tests that compare the fights with the browser's.
static var on := true
static var _of := {}


static func of(id: String) -> String:
	if _of.is_empty():
		for n in NatureData.NATURES:
			for who in NatureData.NATURES[n].who: _of[who] = n
	return _of.get(id, "")


static func known(nature: String, el: String) -> bool: return Save.d.natures.get(nature, []).has(el)


## Your element el lands on it, about to leave its status.
static func react(e: Enemy, el: String, done: float, mods: Dictionary) -> void:
	if not on or e.hp <= 0 or e.trouble != "" or ForgeFoes.cool(e, el): return
	var nature := of(e.def.id)
	if nature == "" or not NatureData.TABLE[nature].has(el) or Run.time < e.nat_again.get(el, -9.0): return
	var what: String = NatureData.TABLE[nature][el][0]
	# iron only splits while it burns; stone, once this hit makes it hot enough
	if nature == "iron" and what == "crack" and el != "earth" and e.st.fire <= 0: return
	if nature == "stone" and el == "fire" and (e.burn_stacks if e.st.fire > 0 else 0) + (2 if Rules.mile("fire", "Flashpoint") else 1) < NatureData.HOT_STONE: return
	if not _do(e, el, what, done, mods): return
	e.nat_again[el] = Run.time + (NatureData.AGAIN_BOSS if e.tier == "boss" else NatureData.AGAIN_STIR if what == "stir" else NatureData.AGAIN)
	e.nat[what] = Run.time + {"crack": NatureData.CRACK_SECS, "slow": NatureData.SLOW_SECS, "shrink": NatureData.SHRINK_SECS, "sweep": NatureData.SWEEP_SECS, "stir": 1.2, "cut": .5}.get(what, 0.0)
	var first := not known(nature, el)
	# (above the line that says its page is new)
	Run.txt(e.x, e.y - e.r - 48, NatureData.WORDS[what], NatureData.STIR_COLOR if what == "stir" else Magic.color(el), first)
	if first:
		if not Save.d.natures.has(nature): Save.d.natures[nature] = []
		Save.d.natures[nature].append(el)
		Bestiary.met(e.def.id).new = true


## The part that happens at once; false when there was nothing to do it to.
static func _do(e: Enemy, el: String, what: String, done: float, mods: Dictionary) -> bool:
	match what:
		"cut":
			if Foretell.coming(e) <= 0: return false
			e.cd = Foretell.next(e).cd * (.8 if e.tier == "boss" else .9)
			e.atk_idx += 1
		"stir":
			if e.cd <= Foretell.LEAD: return false
			e.cd = maxf(Foretell.LEAD, e.cd * NatureData.STIR)
		"spread":
			var to := Run.E.filter(func(o): return o != e and o.hp > 0 and o.trouble == "" and o.yielded == "" and o.st[el] <= 0 and o.position.distance_to(e.position) < NatureData.SPREAD_NEAR)
			if to.is_empty(): return false
			to.sort_custom(func(a, b): return a.position.distance_squared_to(e.position) < b.position.distance_squared_to(e.position))
			for o in to.slice(0, NatureData.SPREAD_MAX):
				Run.line(e.x, e.y, o.x, o.y, Magic.color(el), 3, .35)
				Combat.apply_status(o, el, done * .5, mods, true, e.x, e.y)
	return true


## A hit on a cracked creature stuns it (less, on a strong one), and the crack is spent.
static func found_crack(e: Enemy) -> void:
	if e.nat.crack <= Run.time or e.hp <= 0: return
	e.nat.crack = -9.0
	Combat.stun_e(e, NatureData.CRACK_STUN)
	Run.ring(e.x, e.y, e.r + 16, "#ffffff", .3)


static func pace(e: Enemy) -> float: return 1 - NatureData.SLOW if e.nat.slow > Run.time else 1.0
static func swept(e: Enemy) -> float: return NatureData.SWEEP if e.nat.sweep > Run.time else 1.0


## What a shrunk creature has just cast reaches half as far.
static func shorten(e: Enemy, x: Dictionary) -> void:
	if e.nat.shrink <= Run.time: return
	var k := NatureData.SHRINK
	if x.get("kind", "") == "line":
		x.x2 = lerpf(x.x, x.x2, k)
		x.y2 = lerpf(x.y, x.y2, k)
	elif x.has("max"): x.max *= k
	elif x.has("vx"): x.life *= k
	elif x.has("r"): x.r *= k


# ---------- on the creatures ----------
static func draw(ci: CanvasItem) -> void:
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.trouble != "" or of(e.def.id) == "": continue
		var at := e.position
		var r := StoneArt.edge(e)
		var left := func(k: String) -> float: return e.nat[k] - Run.time
		if left.call("crack") > 0:
			# cracks across it, from one side to the other
			var g := RandomNumberGenerator.new()
			g.seed = e.get_instance_id()
			for i in 3:
				var a := i * TAU / 3 + g.randf_range(-.4, .4)
				var pts := PackedVector2Array([at])
				for j in range(1, 5): pts.append(at + Vector2.from_angle(a + g.randf_range(-.35, .35)) * r * j / 4.0)
				ci.draw_polyline(pts, Color(0, 0, 0, .75), 4, true)
				ci.draw_polyline(pts, Color("#fff3d0"), 1.6, true)
		if left.call("shrink") > 0:
			# rings closing in on it
			for i in 2:
				var f := fmod(Run.time * .9 + i * .5, 1.0)
				ci.draw_arc(at, r + 18 * (1 - f), 0, TAU, 32, Color(.85, .9, 1, .9 * f), 3, true)
		if left.call("slow") > 0:
			# heavy: it drags its feet
			for i in 3: ci.draw_arc(at, r + 5 + i * 5, PI * .3, PI * .7, 12, Color("#ead6a8", .95 - i * .22), 3.5, true)
		if left.call("sweep") > 0 and Vector2(e.kx, e.ky).length() > 20:
			var back := -Vector2(e.kx, e.ky).normalized()
			for i in 3:
				var o := at + back.orthogonal() * (i - 1) * r * .7 + back * (r + 3)
				ci.draw_line(o, o + back * (22 - absi(i - 1) * 6), Color(1, 1, 1, .7), 2.5, true)
		if left.call("stir") > 0:
			# it flares up in its own colour
			var f: float = left.call("stir") / 1.2
			var c := Color(e.def.c).lightened(.25)
			ci.draw_arc(at, r + 3, 0, TAU, 40, Color(c, f), 4, true)
			for i in 9:
				var a := i * TAU / 9 + Run.time * 1.5
				var d := Vector2.from_angle(a)
				ci.draw_line(at + d * (r + 7), at + d * (r + 9 + 15 * f), Color(c, f), 3, true)
		if left.call("cut") > 0:
			# what it was gathering falls apart
			var f: float = 1 - left.call("cut") / .5
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8 + .2)
				ci.draw_line(at + d * (r + 6 + 22 * f), at + d * (r + 14 + 26 * f), Color(1, 1, 1, 1 - f * .7), 3.5, true)

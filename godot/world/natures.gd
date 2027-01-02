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


## Under what name what you find out of this creature is kept.
static func page(id: String) -> String: return id if NatureData.NATURES[of(id)].get("each", false) else of(id)
static func known(id: String, key: String) -> bool: return of(id) != "" and Save.d.natures.get(page(id), []).has(key)


## Your element el lands on it, about to leave its status.
static func react(e: Enemy, el: String, done: float, mods: Dictionary) -> void:
	if not on or e.hp <= 0 or e.trouble != "" or cut(e, el): return
	var nature := of(e.def.id)
	if nature == "" or not NatureData.TABLE[nature].has(el) or Run.time < e.nat_again.get(el, -9.0): return
	var what: String = NatureData.TABLE[nature][el][0]
	if what == "cut": return
	# iron and glass only split while they burn; stone, and wet paper, once this hit makes them hot enough
	if what == "crack" and nature in ["iron", "inkwell", "tank"] and el != "earth" and e.st.fire <= 0: return
	if nature == "swims" and not WaterFoes.wet(e.position): return
	if nature in ["stone", "paper"] and el == "fire" and (e.burn_stacks if e.st.fire > 0 else 0) + (2 if Rules.mile("fire", "Flashpoint") else 1) < NatureData.HOT_STONE: return
	if not _do(e, el, what, done, mods): return
	e.nat_again[el] = Run.time + (NatureData.AGAIN_BOSS if e.tier == "boss" else NatureData.AGAIN_STIR if what == "stir" else NatureData.AGAIN)
	e.nat[what] = Run.time + {"crack": NatureData.CRACK_SECS, "slow": NatureData.SLOW_SECS, "shrink": NatureData.SHRINK_SECS, "sweep": NatureData.SWEEP_SECS, "stir": 1.2}.get(what, 0.0)
	_tell(e, el, el, what)


static func _tell(e: Enemy, key: String, el: String, what: String) -> void:
	var first := not known(e.def.id, key)
	# (above the line that says its page is new)
	Run.txt(e.x, e.y - e.r - 48, NatureData.WORDS[what], NatureData.STIR_COLOR if what == "stir" else Magic.color(el), first)
	if first:
		Save.d.natures.get_or_add(page(e.def.id), []).append(key)
		Bestiary.met(e.def.id).new = true


## The part that happens at once; false when there was nothing to do it to.
static func _do(e: Enemy, el: String, what: String, done: float, mods: Dictionary) -> bool:
	match what:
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


# ---------- cutting an attack short ----------

## The attack it is charging, as it is seen: {left, total (seconds), tele, trap}; {} if none.
static func charge(e: Enemy) -> Dictionary:
	if e.hp <= 0 or e.stun > 0 or e.frozen > 0: return {}
	var out := {}
	for t in Run.TE:
		if t.t > 0 and is_same(t.get("by"), e) and not t.get("hazard", false) and (out.is_empty() or t.t < out.left): out = {"left": t.t, "total": t.total, "tele": t}
	for r in Run.TR:
		if r.team == "enemy" and r.t > 0 and is_same(r.get("by"), e) and (out.is_empty() or r.t < out.left): out = {"left": r.t, "total": r.t + r.age, "trap": r}
	if not out.is_empty(): return out
	if WaterFoes.flicks(e): return {"left": e.cast_len - e.act.t, "total": e.cast_len}
	if StoneArt.winding(e): return {"left": e.cd, "total": StoneArt.lead(e)}
	return {}


## Which of its own reactions cuts what it is charging now ("" if none does).
static func _cuts(e: Enemy, el: String) -> String:
	var nature := of(e.def.id)
	if nature == "": return ""
	for key: String in NatureData.TABLE[nature]:
		if NatureData.TABLE[nature][key][0] != "cut" or (el != "" and key.get_slice("/", 0) != el): continue
		if nature == "tank" and not WaterFoes.flicks(e): continue      # (its claw has nothing to freeze)
		return key
	return ""


## Is it in the last moment of a charge that can be cut (by el, or by any)? It shines.
static func ripe(e: Enemy, el := "") -> bool:
	if not on or e.owes or e.trouble != "" or _cuts(e, el) == "" or (e.tier == "boss" and Run.time < e.nat_again.get("cut", -9.0)): return false
	var c := charge(e)
	return not c.is_empty() and c.left <= (NatureData.CUT_LONG if c.total > NatureData.LONG else NatureData.CUT)


## Anything of yours of that element, whatever its form, reaches it in that moment: it loses that attack, and waits for the next all over again.
static func cut(e: Enemy, el: String) -> bool:
	if not ripe(e, el): return false
	var key := _cuts(e, el)
	var c := charge(e)
	if c.has("trap"):
		Run.TR = Run.TR.filter(func(r): return not is_same(r, c.trap))
		MarshArt.shut(c.trap)
	elif c.has("tele"):
		Run.FX = Run.FX.filter(func(f): return not (f.type == "arrow" and is_same(f.tr, c.tele)))
		Run.TE = Run.TE.filter(func(t): return not is_same(t, c.tele))
	else: e.atk_idx += 1
	if WaterFoes.is_it(e): WaterFoes.drop(e)
	elif NightFoes.is_it(e): NightFoes.drop(e)
	elif ForgeFoes.is_it(e): ForgeFoes.cut(e)
	e.cast_len = 0.0
	e.missed()
	e.cd = Foretell.next(e).cd * (.8 if e.tier == "boss" else .9)
	if e.def.id == "flarecaller": e.cd = ForgeFoeData.COOL_REST
	e.owes = true
	e.nat_again["cut"] = Run.time + NatureData.AGAIN_BOSS
	e.nat.cut = Run.time + .5
	_tell(e, key, el, "cut")
	return true


## An attack of whoever this is has gone out: another may be cut.
static func out(x: Dictionary) -> void: if x.get("by") is Enemy and is_instance_valid(x.by): x.by.owes = false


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
		# its last moment: all of it shines, twice or three times, quickly
		var now := ripe(e)
		if now: e.self_modulate = Color.WHITE * (1.25 + .55 * absf(sin(Run.time * 16)))
		elif e.ripe: e.self_modulate = Color.WHITE
		e.ripe = now
		if e.hp > 0 and NatureData.GATHERS.has(e.def.id) and StoneArt.winding(e): _gathers(ci, e)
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


## The cold that one with no picture of its own gathers before it throws it: a splinter that grows at its side, toward you.
static func _gathers(ci: CanvasItem, e: Enemy) -> void:
	var k: float = 1 - e.cd / StoneArt.lead(e)
	var d := (StoneArt._whom(e).position - e.position).normalized()
	var n := d.orthogonal()
	var at := e.position + d * (e.r + 9)
	var s := 3.0 + 8.0 * k
	var pts := PackedVector2Array([at + d * s * 1.3, at + n * s * .7, at - d * s, at - n * s * .7])
	ci.draw_colored_polygon(pts, Color("#dff6ff"))
	ci.draw_colored_polygon(PackedVector2Array([pts[0], pts[1], pts[2]]), Color("#9fdcf5"))
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), Color("#16323f"), 2.0, true)
	for i in 4:
		var f := fmod(k * 2.2 + i * .25, 1.0)
		ci.draw_circle(at + Vector2.from_angle(i * 1.7 + 1) * (1 - f) * 24, 1.8, Color(Color("#e8fbff"), f), true, -1, true)

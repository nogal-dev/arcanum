extends RefCounted
## What creatures are made of (docs/naturalezas.md): each reaction, its waits, what your bestiary writes, Maren's story.
## Run one part alone: node tools/godot/test.mjs natures <part>; film-<creature>: cut once, and then its next one, from close, for a video.

const PARTS := ["table", "good", "cuts", "cuts2", "early", "forms", "own", "stir", "strong", "pages", "maren", "look"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("film-"):
			await _film(a.trim_prefix("film-"))
			return
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	Run.fixed_random = -1


func _clear() -> void:
	for e in Run.E.duplicate(): e.queue_free()
	Run.E.clear()
	for l in [Run.TE, Run.PR, Run.WV, Run.TR, Run.EO, Run.TX, Run.FX]: l.clear()


## A creature near the mage that has seen you, standing still, with an attack still far off.
func _add(id: String, off := Vector2(150, 0), tier := "normal") -> Enemy:
	var e := Enemy.make(id, t.player().position + off, 3, tier)
	main.world.add_creature(e)
	e.sp = 0
	e.aggro = true
	e.cd = 2.0
	e.max = 9999
	e.hp = 9999
	return e


func _hit(e: Enemy, el: String, opts := {}) -> void: Combat.hit_enemy(e, 1.0, el, Rules.mods_for(el, "orb"), opts)
func _said(word: String) -> bool: return Run.TX.any(func(x): return x.s == NatureData.WORDS[word])


func _start(zone := "quarry") -> void:
	await t.from_save("mid", zone)
	Run.fixed_random = .99
	_clear()


## The table holds together: every creature has one nature at most, and its own element is the only bad reaction.
func _table() -> void:
	await _start()
	var own := {"ember": "fire", "stone": "earth", "water": "water", "frost": "frost", "air": "wind", "iron": "steel", "plant": "plant"}
	var seen := []
	for n in NatureData.NATURES:
		for who in NatureData.NATURES[n].who:
			t.check((WorldData.ENEMIES.has(who) or DeepData.FOES.has(who) or Bestiary.has(who) or who == "sickles") and not seen.has(who), "%s exists and is made of one thing" % who)
			seen.append(who)
		var row: Dictionary = NatureData.TABLE[n]
		if own.has(n): t.check(row.keys().filter(func(el): return row[el][0] == "stir") == [own[n]], "%s is stirred up by its own element, and by no other" % n)
		t.check(row.values().all(func(v): return NatureData.WORDS.has(v[0])), "every reaction of %s has its word" % n)
	var none := Bestiary.has("tide") and Natures.of("tide") == "" and Natures.of("bandit") == "" and Natures.of("forgemother") == "" and ["witch", "tempest", "galecaller", "skylancer", "icespider"].all(func(id): return Natures.of(id) == "")
	t.check(none, "people and the dungeon masters are made of nothing in particular")
	TranslationServer.set_locale("es")
	var same := []
	for n in NatureData.TABLE:
		for v in NatureData.TABLE[n].values():
			if Bestiary.T(v[1]) == v[1] or Bestiary.T(NatureData.WORDS[v[0]]) == NatureData.WORDS[v[0]]: same.append(v[1])
	for s in NatureData.TALES.values() + [NatureData.ASK_MAREN]:
		if Bestiary.T(s) == s: same.append(s)
	t.check(same.is_empty(), "all of it answers in Spanish %s" % [same])
	TranslationServer.set_locale("es" if Save.settings.lang == "" else Save.settings.lang)


func _good() -> void:
	await _start()
	var e: Enemy
	# shrink
	_clear()
	e = _add("cinderling")
	var a: Dictionary = Foretell.next(e)
	Creatures.attack(e, a)
	var whole: Dictionary = Run.PR[-1].duplicate()
	_hit(e, "earth")
	t.check(_said("shrink"), "earth shrinks an ember creature")
	e.stun = 0
	e.cd = .01
	Run.PR.clear()
	for i in 8:
		if Run.PR.is_empty(): await t.step(1)
	var got: float = Run.PR[0].life if Run.PR.size() else -1.0
	t.check(got > 0 and got < whole.life * .55, "its next bolt lives half as long (%.2f of %.2f)" % [got, whole.life])
	t.check(e.nat.shrink < Run.time, "and only that one")
	var line := {"kind": "line", "x": 0.0, "y": 0.0, "x2": 100.0, "y2": 0.0, "r": 0.0}
	var ring := {"kind": "ring", "x": 0.0, "y": 0.0, "x2": 0.0, "y2": 0.0, "r": 80.0}
	e.nat.shrink = Run.time + 1
	Natures.shorten(e, line)
	Natures.shorten(e, ring)
	t.check(line.x2 == 50 and ring.r == 40, "lines and rings too")
	# slow
	_clear()
	e = _add("brute")
	t.check(Natures.pace(e) == 1, "at its own pace")
	_hit(e, "water")
	t.check(_said("slow") and is_equal_approx(Natures.pace(e), .6), "water slows stone by 40%")
	Run.time += NatureData.SLOW_SECS + .1
	t.check(Natures.pace(e) == 1, "for a while")
	# crack
	_clear()
	e = _add("glacier")
	_hit(e, "earth", {"no_status": true})
	t.check(not _said("crack"), "a splash, which leaves no status, does nothing")
	_hit(e, "steel")
	t.check(_said("crack") and e.stun <= 0, "steel cracks ice")
	_hit(e, "wind", {"no_status": true})
	t.check(is_equal_approx(e.stun, NatureData.CRACK_STUN), "the next hit stuns it (%.2f)" % e.stun)
	e.stun = 0
	_hit(e, "wind", {"no_status": true})
	t.check(e.stun <= 0, "once")
	# stone needs three stacks, iron has to be burning
	_clear()
	e = _add("brute")
	_hit(e, "fire")
	t.check(not _said("crack"), "one flame is not enough to split stone")
	for i in 3: _hit(e, "fire")
	t.check(_said("crack"), "three stacks are")
	_clear()
	e = _add("sentinel")
	_hit(e, "frost")
	t.check(not _said("crack"), "frost does nothing special to cold iron")
	e.st.fire = 3.0
	_hit(e, "frost")
	t.check(_said("crack"), "on burning iron it does")
	# spread
	_clear()
	e = _add("lurker")
	_hit(e, "fire")
	t.check(not _said("spread"), "nothing to spread to, nothing spreads")
	var near := [_add("imp", Vector2(200, 0)), _add("imp", Vector2(150, 60)), _add("imp", Vector2(150, -90))]
	var far := _add("imp", Vector2(150, 400))
	_hit(e, "fire")
	t.check(_said("spread") and near.filter(func(o): return o.st.fire > 0).size() == 2 and far.st.fire <= 0, "fire jumps from a plant to the two nearest")
	# sweep
	var went := []
	for id in ["cinderling", "tide"]:
		_clear()
		e = _add(id)
		var x0 := e.x
		_hit(e, "wind")
		e.kx = 200
		e.ky = 0
		await t.step(30)
		went.append(e.x - x0)
	t.check(went[0] > went[1] * 1.6, "wind carries an imp about twice as far (%.0f and %.0f)" % went)


const ALL := [["imp", "water", 200], ["cinderling", "water", 200], ["flarecaller", "frost", 70], ["emberlancer", "water", 200], ["archer", "fire", 200], ["rimeling", "fire", 200], ["glacier", "fire", 90],
	["lurker", "steel", 200], ["octoreader", "fire", 110], ["inkcrab", "frost", 200], ["frostworm", "fire", 110]]

## It charges by itself until the last moment, and that is where it is struck. Seconds left, or -1.
func _until(e: Enemy, el := "", most := 420) -> float:
	for i in most:
		await t.step(1)
		t.player().hp = t.player().max
		if Natures.ripe(e, el): return Natures.charge(e).left
	return -1.0


func _off(e: Enemy) -> int: return Run.PR.filter(func(p): return p.team == "enemy").size() + Run.TE.size() + Run.TR.size()


## Every one that can be cut short: in its last moment, and not twice running.
func _cuts() -> void: await _each(ALL.slice(0, 6))
func _cuts2() -> void: await _each(ALL.slice(6))


func _each(list: Array) -> void:
	for q in list:
		await _start()
		var e := _add(q[0], Vector2(q[2], 0))
		e.cd = .9
		var left: float = await _until(e, q[1])
		t.check(left > .4 and left <= (.8 if q[0] == "octoreader" else .5), "%s: its last moment begins (%.2f left)" % [q[0], left])
		if left < 0: continue
		await t.step(6)
		t.check(e.self_modulate.r > 1.1, "%s shines" % q[0])
		if q[0] in ["octoreader", "lurker", "rimeling"]: await t.shot("natures-ripe-%s.png" % q[0])
		var hp: float = t.player().hp
		_hit(e, q[1], {"no_status": true})
		t.check(_said("cut") and _off(e) == 0, "%s: cut, and nothing is left of it" % q[0])
		t.check(not e.tried(), "%s: it doesn't count as having gone for you" % q[0])
		await t.step(36)
		t.check(t.player().hp >= hp and e.self_modulate == Color.WHITE, "%s: nothing lands" % q[0])
		Run.TX.clear()
		# the next one always comes out, whatever you throw
		var cut := false
		var out := false
		for i in 560:
			await t.step(1)
			t.player().hp = t.player().max
			if i % 4 == 0 and e.owes: for el in ["water", "frost", "fire", "steel"]: Natures.cut(e, el)
			cut = cut or _said("cut")
			if not e.owes:
				out = true
				break
		t.check(out and not cut, "%s: the next one can't be cut, and goes out" % q[0])
		t.check(await _until(e, q[1], 560) > 0, "%s: and the one after that can" % q[0])


## Too soon, nothing special happens: before it begins, while it waits for you, or early in its charge.
func _early() -> void:
	await _start()
	var e := _add("archer", Vector2(900, 0))
	e.cd = 0.0
	await t.step(20)
	_hit(e, "fire")
	t.check(not _said("cut"), "ready and waiting for you to come near, it can't be cut")
	_clear()
	e = _add("archer", Vector2(200, 0))
	e.cd = .3
	await t.step(4)
	_hit(e, "fire")
	t.check(not _said("cut"), "nor before it begins to draw")
	while Run.TE.is_empty(): await t.step(1)
	await t.step(3)
	_hit(e, "fire")
	t.check(not _said("cut") and Run.TE.size() == 1, "nor as it has just begun")
	_clear()
	e = _add("flarecaller", Vector2(70, 0))
	e.cd = .05
	while Run.TE.is_empty(): await t.step(1)
	await t.step(40)
	_hit(e, "water")
	t.check(not _said("cut") and e.act.do == "boil", "the pot, in the middle of its boil, goes on")
	e = null
	_clear()
	e = _add("inkcrab", Vector2(60, 0))
	e.cd = .05
	while Run.TE.is_empty(): await t.step(1)
	while Run.TE.size() and Run.TE[0].t > .2: await t.step(1)
	_hit(e, "frost")
	t.check(not _said("cut"), "frost doesn't stop the great hermit's claw")
	# a guardian: also in its moment, and not for a while after
	_clear()
	e = _add("warden", Vector2(200, 0), "boss")
	e.cd = .1
	t.check(await _until(e, "water") > 0, "a guardian has its moment as well")
	_hit(e, "water")
	t.check(_said("cut"), "and is cut")
	e.owes = false
	t.check(not Natures.ripe(e), "but not again so soon")


## Any form does: an orb in the air, a beam held, what lies burning on the ground.
func _forms() -> void:
	for form in ["orb", "beam", "aura", "channel"]:
		await _start()
		Save.d.xp.fire = 90000
		Save.d.xp[form] = 90000
		Rules.invalidate()
		var e := _add("octoreader", Vector2(100, 0))
		e.cd = .9
		var P: Player = t.player()
		Run.P.mana = 9999
		var done := false
		for i in 500:
			P.hp = P.max
			P.iframes = .2
			Run.P.mana = 9999
			if Natures.ripe(e):
				if form == "orb": Run.PR.append(Spells.proj({"team": "player", "x": e.x - 40, "y": e.y, "vx": 400.0, "vy": 0.0, "life": .5, "el": "fire", "form": "orb", "dmg": 5.0, "r": 7.0, "mods": Rules.mods_for("fire", "orb")}))
				elif i % 9 == 0: Combat.hit_enemy(e, 1, "fire", Rules.mods_for("fire", form), {"form": form, "no_status": true, "no_proc": true})
			await t.step(1)
			if _said("cut"):
				done = true
				break
		t.check(done, "%s of fire cuts the octopus short" % form)
	await _start()
	var e := _add("octoreader", Vector2(100, 0))
	Run.ZN.append({"kind": "embers", "x": e.x, "y": e.y, "r": 60.0, "t": 0.0, "cd": 0.0, "life": 9.0, "el": "fire", "dmg": 10.0, "mods": Rules.mods_for("fire", "orb")})
	e.cd = .6
	for i in 200:
		t.player().iframes = .2
		await t.step(1)
		if _said("cut"): break
	t.check(_said("cut"), "and so do embers on the ground")


## What animals, paper and glass do of their own.
func _own() -> void:
	await _start()
	var e := _add("imp")
	for el in ["earth", "wind", "frost", "sand"]: _hit(e, el)
	t.check(NatureData.WORDS.keys().all(func(w): return not _said(w)), "earth, wind, frost and sand do nothing special to a salamander")
	for id in ["windweasel", "nightjar", "hawk"]:
		_clear()
		_hit(_add(id), "water")
		t.check(_said("slow"), "water soaks %s" % id)
	_clear()
	e = _add("paperfrog")
	var by := _add("paperfrog", Vector2(190, 30))
	_hit(e, "fire")
	t.check(not _said("spread"), "the frog of wet paper has to dry first")
	for i in 3: _hit(e, "fire")
	t.check(_said("spread") and by.st.fire > 0, "and then it catches, and passes it on")
	_clear()
	e = _add("scrollsnake")
	by = _add("scrollsnake", Vector2(190, 30))
	_hit(e, "fire")
	t.check(_said("spread"), "parchment burns at once")
	for id in ["inkling", "inkcrab"]:
		_clear()
		e = _add(id)
		e.act.hid = true
		_hit(e, "frost")
		t.check(not _said("crack"), "%s: cold glass does nothing" % id)
		e.st.fire = 3.0
		_hit(e, "frost")
		t.check(_said("crack"), "%s: hot glass cracks" % id)
	Save.d.natures = {}
	_clear()
	e = _add("jelly")
	by = _add("jelly", Vector2(190, 30))
	_hit(e, "lightning")
	t.check(_said("spread") and Natures.known("jelly", "lightning") and not Natures.known("eelstrike", "lightning"), "what you find out of one that swims is only of that one")
	_clear()
	_hit(_add("nightjar"), "water")
	t.check(Natures.known("windweasel", "water"), "and of one with feathers, of those with fur as well")


## Its own element.
func _stir() -> void:
	for q in [["imp", "fire"], ["brute", "earth"], ["droplet", "water"], ["archer", "frost"], ["devil", "wind"], ["flarecaller", "fire"], ["sentinel", "steel"], ["lurker", "plant"]]:
		await _start()
		var e := _add(q[0])
		var hp := e.hp
		_hit(e, q[1])
		t.check(_said("stir") and is_equal_approx(e.cd, 1.0), "%s stirs up %s: half the wait (%.2f)" % [q[1], q[0], e.cd])
		t.check(e.hp < hp, "and it hurts it as always")
		e.cd = 2.0
		Run.time += NatureData.AGAIN + .1
		_hit(e, q[1])
		t.check(is_equal_approx(e.cd, 2.0), "not again after %d seconds" % NatureData.AGAIN)
		Run.time += NatureData.AGAIN_STIR - NatureData.AGAIN
		e.cd = 1.0
		_hit(e, q[1])
		t.check(is_equal_approx(e.cd, Foretell.LEAD), "after %d it is, and always with time for its warning" % NatureData.AGAIN_STIR)


## Elites resist, guardians react less often.
func _strong() -> void:
	await _start()
	var e := _add("glacier", Vector2(150, 0), "elite")
	_hit(e, "steel")
	_hit(e, "wind", {"no_status": true})
	t.check(e.stun > 0 and e.stun < NatureData.CRACK_STUN, "an elite is stunned for less (%.2f)" % e.stun)
	_clear()
	e = _add("warden", Vector2(150, 0), "boss")
	_hit(e, "earth")
	t.check(_said("shrink"), "a guardian reacts as well")
	Run.TX.clear()
	Run.time += NatureData.AGAIN + 1
	_hit(e, "earth")
	t.check(not _said("shrink"), "but not again so soon")
	Run.time += NatureData.AGAIN_BOSS
	_hit(e, "earth")
	t.check(_said("shrink"), "only after %d seconds" % NatureData.AGAIN_BOSS)


func _pages() -> void:
	await t.from_save("mid", "cinder")
	t.check(Save.d.natures == {}, "a save from before this starts with nothing found out")
	await _start("cinder")
	Save.d.beasts = {}
	Save.d.natures = {}
	var e := _add("imp")
	Bestiary.faced("imp", "fire", "orb", 1)
	_hit(e, "fire")
	t.check(Natures.known("imp", "fire") and not Natures.known("cinderling", "fire") and Save.d.beasts.imp.new, "the first time, it is written down")
	_clear()
	await t.step(2)
	Save.d.beasts.imp.n = 3
	main.book.open_section("journal", "beasts")
	await t.step(25)
	var b: Array = main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "beast:imp")
	b[0].pressed.emit()
	await t.step(20)
	var words := ""
	for l in main.book.find_children("*", "RichTextLabel", true, false): words += l.get_parsed_text() + "\n"
	for s in [NatureData.TABLE.salamander.fire[1]]: t.check(words.contains(Bestiary.T(s)), "its page says: %s" % Bestiary.T(s))
	t.check(not words.contains(Bestiary.T(NatureData.TABLE.salamander.water[1])), "and not what you haven't seen")
	await t.shot("natures-page.png")


func _maren() -> void:
	for first in NatureData.TALES:
		await t.from_save("new")
		Save.d.first = first
		var again := [false]
		var d: Dictionary = Quests.talk("maren", func(): pass, func(): again[0] = true)
		var ask: Array = d.options.filter(func(o): return o.label == Bestiary.T(NatureData.ASK_MAREN))
		t.check(ask.size() == 1, "you can ask Maren about her first spell (%s)" % first)
		if ask.is_empty(): continue
		ask[0].fn.call()
		var told := Quests.talk("maren", func(): pass, func(): pass)
		t.check(again[0] and told.text == Bestiary.T(NatureData.TALES[first]), "and it was the same as yours")


## All the reactions side by side, for the eye.
func _look() -> void:
	await _start("cinder")
	await t.step(260)
	_clear()
	var i := 0
	for q in [["imp", "cut"], ["cinderling", "shrink"], ["brute", "slow"], ["glacier", "crack"], ["devil", "sweep"], ["imp", "stir"], ["lurker", "stir"], ["archer", "stir"]]:
		var e := _add(q[0], Vector2(150 + (i % 4) * 210, -230 + (i / 4) * 190))
		e.aggro = false
		e.hx = e.x
		e.hy = e.y
		e.nat[q[1]] = Run.time + {"cut": .35, "sweep": .55, "stir": 1.1}.get(q[1], 2.0)
		if q[1] == "sweep": e.kx = 160
		Run.txt(e.x, e.y - e.r - 48, NatureData.WORDS[q[1]], NatureData.STIR_COLOR if q[1] == "stir" else Color("#7fc4ff"), true)
		i += 1
	await t.step(3)
	await t.shot("natures-look.png")
	t.check(true, "seen")


func _film(id: String) -> void:
	var q: Array = ALL.filter(func(x): return x[0] == id)[0]
	await _start()
	await t.step(260)
	_clear()
	var e := _add(id, Vector2(q[2], 0))
	e.cd = 1.3
	var P: Player = t.player()
	var n := 0
	var thrown := false
	var cam := Camera2D.new()
	main.world.add_child(cam)
	cam.zoom = Vector2.ONE * 2.6
	cam.make_current()
	cam.global_position = (P.position + e.position) / 2
	main.hud.visible = false
	for i in 560:
		P.hp = P.max
		P.iframes = .2
		var c := Natures.charge(e)
		if not thrown and not c.is_empty() and c.left < .5:
			thrown = true
			var d := (e.position - P.position).normalized()
			Run.PR.append(Spells.proj({"team": "player", "x": P.x + d.x * 24, "y": P.y + d.y * 24, "vx": d.x * 620, "vy": d.y * 620, "life": .8, "el": q[1], "form": "orb", "dmg": 5.0, "r": 7.0, "mods": Rules.mods_for(q[1], "orb")}))
		await t.step(1)
		if i % 2: continue
		await RenderingServer.frame_post_draw
		main.get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../test/look/nat-%s-%03d.jpg" % [id, n]), .9)
		n += 1

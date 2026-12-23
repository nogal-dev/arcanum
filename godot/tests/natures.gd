extends RefCounted
## What creatures are made of (docs/naturalezas.md): each reaction, its waits, what your bestiary writes, Maren's story.
## Run one part alone: node tools/godot/test.mjs natures <part>

const PARTS := ["table", "good", "stir", "strong", "pages", "maren", "look"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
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


func _hit(e: Enemy, el: String, opts := {}) -> void: Combat.hit_enemy(e, 1.0, el, Rules.mods_for(el, "ball"), opts)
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
			t.check((WorldData.ENEMIES.has(who) or DeepData.FOES.has(who)) and not seen.has(who), "%s exists and is made of one thing" % who)
			seen.append(who)
		var row: Dictionary = NatureData.TABLE[n]
		t.check(row.keys().filter(func(el): return row[el][0] == "stir") == [own[n]], "%s is stirred up by its own element, and by no other" % n)
		t.check(row.values().all(func(v): return NatureData.WORDS.has(v[0])), "every reaction of %s has its word" % n)
	var none := Bestiary.has("tide") and Natures.of("tide") == "" and Natures.of("bandit") == "" and Natures.of("forgemother") == ""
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
	# cut: only just before it attacks
	var e := _add("imp")
	_hit(e, "water")
	t.check(not _said("cut") and is_equal_approx(e.cd, 2.0), "water does nothing special to an imp that isn't about to attack")
	e.cd = .3
	e.st.water = 0
	var idx := e.atk_idx
	_hit(e, "water")
	t.check(_said("cut") and e.cd > .6 and e.atk_idx == idx + 1, "just before, it loses that attack (%.2f to the next)" % e.cd)
	e.cd = .3
	_hit(e, "water")
	t.check(e.cd < .4, "and not again for a while")
	Run.time += NatureData.AGAIN + .1
	_hit(e, "water")
	t.check(e.cd > .6, "until it has passed")
	# shrink
	_clear()
	e = _add("imp")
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
	for id in ["imp", "tide"]:
		_clear()
		e = _add(id)
		var x0 := e.x
		_hit(e, "wind")
		e.kx = 200
		e.ky = 0
		await t.step(30)
		went.append(e.x - x0)
	t.check(went[0] > went[1] * 1.6, "wind carries an imp about twice as far (%.0f and %.0f)" % went)


## Its own element.
func _stir() -> void:
	for q in [["imp", "fire"], ["brute", "earth"], ["droplet", "water"], ["archer", "frost"], ["hawk", "wind"], ["sentinel", "steel"], ["lurker", "plant"]]:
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
	Bestiary.faced("imp", "fire", "ball", 1)
	_hit(e, "fire")
	t.check(Natures.known("ember", "fire") and Save.d.beasts.imp.new, "the first time, it is written down")
	_hit(e, "earth")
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
	for s in [NatureData.TABLE.ember.fire[1], NatureData.TABLE.ember.earth[1]]: t.check(words.contains(Bestiary.T(s)), "its page says: %s" % Bestiary.T(s))
	t.check(not words.contains(Bestiary.T(NatureData.TABLE.ember.water[1])), "and not what you haven't seen")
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
	for q in [["imp", "cut"], ["imp", "shrink"], ["brute", "slow"], ["glacier", "crack"], ["hawk", "sweep"], ["imp", "stir"], ["lurker", "stir"], ["archer", "stir"]]:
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

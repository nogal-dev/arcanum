extends "res://tests/late.gd"
## The twelve shields (v0.182, Shields, ShieldFX): node tools/godot/test.mjs shields <part>
## close: what each does to whoever strikes it, in time and perfect; thrown: to what is thrown at it; turn: wind, round you and away, by a wall, with a master;
## stays: sand, steam and steel, afterwards; feel: the pause, the notes, the options; keys: from the bar, with real creatures; keys2; solo-<element>: filmed;
## frames: how long one takes.
const SH_PARTS := ["close", "close2", "thrown", "thrown2", "turn", "stays", "feel", "book", "keys", "keys2", "fast"]
const EACH := 100.0 / (14.0 / 12.0)


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _movie(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in SH_PARTS)
	for part in SH_PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_s_" + part)


func _clean() -> void:
	super()
	Run.shield.t = 0.0
	Run.SHIELDS = []
	Shields.wipe()
	for e in Run.E: for k in ["spun", "dazed", "paced", "grit", "blind", "hurled"]: if e.has_meta(k): e.remove_meta(k)


func _raise(el: String, age: float, mods := {}) -> Dictionary:
	var m := _plain()
	m.merge(mods, true)
	Spells._shield(el, EACH, m, t.player().x + 100, t.player().y)
	Run.shield.age = age
	return Run.shield


## It strikes you from where it stands.
func _strike(e: Enemy) -> void: Combat.blocked("", "strike", e.def.id, {"x": e.x, "y": e.y, "by": e, "dmg": 50.0})


## Something thrown at you, about to arrive.
func _bolt(e, el: String, dmg: float, a := 0.0, far := 90.0) -> void:
	var P: Player = t.player()
	var p := P.position + Vector2.from_angle(a) * far
	var v := -Vector2.from_angle(a) * 380
	Run.PR.append(Spells.proj({"team": "enemy", "x": p.x, "y": p.y, "vx": v.x, "vy": v.y, "life": 2.0, "el": el, "dmg": dmg, "r": 8.0, "who": e.def.id if e != null else "", "by": e}))


# ---- up close

func _s_close() -> void: await _each_close(["fire", "water", "earth", "lightning", "steel", "plant"])
func _s_close2() -> void: await _each_close(["frost", "sand", "steam", "light", "dark", "wind"])


func _each_close(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	var want := {"fire": [60, 120], "earth": [80, 80], "lightning": [70, 110], "dark": [40, 90]}
	for el in some:
		for pf in 2:
			_clean()
			await t.step(2)
			var e := _doll(Vector2(62, 0))
			var by := _doll(Vector2(150, 60))
			var off := _doll(Vector2(-90, 0))
			await t.step(2)
			for q in [e, by, off]: q.hp = 99999.0
			P.hp = P.max * .5
			P.dash_cd = 1.0
			_point(Vector2(200, 0))
			_raise(el, .02 if pf else .3)
			for q in [e, by, off]: Run.shield.touched[q] = true      # (without what touching it leaves)
			var at := e.position
			_strike(e)
			var name_ := "%s%s" % [el, ", perfect" if pf else ""]
			await t.step(4 if pf else 1)
			await t.step(12)
			var stunned: bool = e.stun > 0
			var frozen: bool = e.frozen > 0
			var rooted: float = e.st.plant
			var healed: float = P.hp - P.max * .5
			var f := Combat.speed_factor(e, true)
			await t.step(16)
			var slab: float = e.stun
			var got := _lost(e)
			if want.has(el): t.check(_near(got, want[el][pf], 13 if el == "fire" else 4), "%s: %d, it should be %d" % [name_, got, want[el][pf]])
			elif el == "light": t.check(got >= 50 and got <= 100, "%s: %d, several rays" % [name_, got])
			else: t.check(got <= 4, "%s: no harm (%d)" % [name_, got])
			t.check(_lost(off) == (55 if el == "lightning" and pf else 0), "%s: whoever is behind you, nothing" % name_)
			match el:
				"fire": t.check((e.position.x - at.x > 50) == (pf == 1), "%s: thrown back %d" % [name_, e.position.x - at.x])
				"water": t.check(e.position.x - at.x > 25, "%s: pushed %d" % [name_, e.position.x - at.x])
				"earth": t.check(slab > (.6 if pf else .1), "%s: stunned %.2f" % [name_, slab])
				"lightning": t.check(_near(_lost(by), 55 * pf, 4), "%s: the next, %d" % [name_, _lost(by)])
				"steel": t.check(stunned, "%s: open" % name_)
				"plant":
					t.check(rooted > (1.0 if pf else .2), "%s: held %.2f" % [name_, rooted])
					t.check(healed > P.max * (.035 if pf else .017) and healed < P.max * (.07 if pf else .045), "%s: healed %.1f %%" % [name_, healed / P.max * 100])
				"frost": t.check(frozen if pf else f > .2 and f < .6, "%s: %s" % [name_, "frozen" if pf else "half as slow: %.2f" % f])
				"light":
					t.check(Run.FLAMES.size() == 1, "%s: one flame at your side (%d)" % [name_, Run.FLAMES.size()])
					t.check(e.has_meta("blind") == (pf == 1), "%s: blind" % name_)
				"steam": t.check(e.has_meta("dazed") and Shields.decoy.is_empty() == (pf == 0), "%s: it has lost you" % name_)
				"sand": t.check(Shields.guard.n == 1 + pf, "%s: it stays for %d" % [name_, Shields.guard.n])
				"dark": t.check(Umbra.dark(e) == 1 + pf, "%s: its shadow, %d" % [name_, Umbra.dark(e)])
				"wind": t.check(P.dash_cd <= 0 if pf else P.dash_cd > 0, "%s: your dash" % name_)
			await t.step(130)
			t.check(Run.SHIELDS.is_empty(), "%s: nothing left of it" % name_)


# ---- from afar

func _s_thrown() -> void: await _each_thrown(["fire", "water", "earth", "lightning", "steel", "plant"])
func _s_thrown2() -> void: await _each_thrown(["frost", "sand", "steam", "light", "dark", "wind"])


func _each_thrown(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	for el in some:
		for pf in 2:
			_clean()
			await t.step(2)
			var far := _doll(Vector2(330, 0))
			var back := _doll(Vector2(-200, 0))
			await t.step(2)
			for q in [far, back]: q.hp = 99999.0
			P.hp = P.max
			_point(Vector2(300, 0))
			_raise(el, -.1 if pf else .25)
			_bolt(far, "fire", 40.0)
			await t.step(8)
			var name_ := "%s%s" % [el, ", perfect" if pf else ""]
			t.check(Run.shield.has("hits") and Run.SHIELDS.size() == 1 and Run.SHIELDS[0].hits.size() == 1, "%s: stopped" % name_)
			var swallowed: bool = Run.PR.is_empty()
			await t.step(80)
			t.check(P.hp >= P.max - .01, "%s: nothing reaches you" % name_)
			var got := _lost(far)
			match el:
				"water": t.check(swallowed and _near(got, 60 if pf else 40, 8), "%s: back where you aim, %d" % [name_, got])
				"lightning": t.check(_near(got, 110 if pf else 70, 4), "%s: to who threw it, %d" % [name_, got])
				"dark": t.check(_near(got, 90 * pf, 4), "%s: after who threw it, %d" % [name_, got])
				"wind": t.check(got == 0 and _near(_lost(back), 40 * pf, 8), "%s: behind you, %d" % [name_, _lost(back)])
				"frost": t.check(Shields.ice.size() == 1 and _near(Shields.ice[0].R, 76 if pf else 44), "%s: ice where it fell" % name_)
				"steam": t.check(Shields.decoy.is_empty() == (pf == 0), "%s: your shape" % name_)
				"steel": t.check(got == 0 and (Run.time < Shields.edge) == (pf == 1), "%s: aside" % name_)
				_: t.check(got == 0 or el == "fire", "%s: %d" % [name_, got])
			await t.step(110)
	# several at once, and water lets them all go
	_clean()
	await t.step(2)
	_point(Vector2(300, 0))
	_raise("water", .3)
	for a in [-.5, 0.0, .5]: _bolt(null, "frost", 10.0, a)
	await t.step(12)
	t.check(Run.PR.is_empty() and Run.SHIELDS[0].hits.size() == 3, "three in the wave")
	await t.step(26)
	t.check(Run.PR.filter(func(p): return p.team == "player").size() == 3, "and the three come out: %d" % Run.PR.size())


# ---- wind

func _s_turn() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	for aim: Vector2 in [Vector2(200, 0), Vector2(0, 200), Vector2(-200, 0), Vector2(0, -200)]:
		_clean()
		await t.step(2)
		var e := _doll(Vector2(60, 0))
		_point(aim)
		await t.step(3)
		_raise("wind", .02)
		_strike(e)
		await t.step(60)
		var v := e.position - P.position
		print("   aim ", (P.aim - P.position).round())
		t.check(v.normalized().dot(aim.normalized()) > .6 and v.length() > (110 if aim.y == 0 else 75), "aiming at %s it ends at %s" % [aim, v.round()])
		t.check(not e.has_meta("spun"), "and it is let go")
	_clean()
	await t.step(2)
	var e := _doll(Vector2(60, 0))
	await t.step(2)
	_raise("wind", .3)
	_strike(e)
	await t.step(28)
	t.check((e.position - P.position).x < 0, "in time: it has gone past, %s" % (e.position - P.position).round())
	t.check(e.has_meta("spun"), "with its back to you")
	await t.step(40)
	t.check(not e.has_meta("spun"), "half a second, no more")
	# a master doesn't go round
	_clean()
	await t.step(2)
	var b := _doll(Vector2(70, 0), "boss")
	await t.step(2)
	_raise("wind", .02)
	P.dash_cd = 1.0
	_strike(b)
	await t.step(30)
	t.check(not b.has_meta("spun") and b.position.x > P.x + 60 and P.dash_cd <= 0, "a master stays before you, and your dash is ready")
	# against a wall behind you
	await _find(6, true)
	P.position += Vector2(6 * 48 + 30, 0)
	await t.step(2)
	var w := _doll(Vector2(-60, 0))
	await t.step(2)
	_point(Vector2(-200, 0))
	Spells._shield("wind", EACH, _plain(), P.x - 100, P.y)
	Run.shield.age = .02
	_strike(w)
	await t.step(60)
	t.check(not w.has_meta("spun") and not t.main.world.zone.blocks_magic(w.position, 4, 0), "by a wall it isn't put inside it")


# ---- afterwards

func _s_stays() -> void:
	await _open()
	var P: Player = t.player()
	var from := {"x": P.x - 100, "y": P.y, "dmg": 20.0}
	for pf in 2:
		_clean()
		await t.step(2)
		var e := _doll(Vector2(60, 0))
		await t.step(2)
		_raise("sand", .02 if pf else .3)
		_strike(e)
		await t.step(60)
		P.hp = P.max
		for i in 1 + pf: Combat.hit_player(20, "fire", "orb", from)
		t.check(P.hp >= P.max - .01, "the sand stops %d by itself" % (1 + pf))
		Combat.hit_player(20, "", "strike", from)
		t.check(P.hp < P.max - 5, "and not the next")
		t.check(Run.SHIELDS.all(func(w): return w.hits.size() == 1), "what it stops alone doesn't count")
	_clean()
	_raise("sand", .3)
	await t.step(60)
	P.hp = P.max
	Combat.hit_player(20, "", "strike", from)
	t.check(P.hp < P.max - 5, "with nothing stopped, nothing stays")
	# steel's edge: one, and not another shield
	_clean()
	await t.step(2)
	var e := _doll(Vector2(60, 0))
	await t.step(2)
	_raise("steel", .02)
	_strike(e)
	t.check(Run.time < Shields.edge and not Shields.sharp("shield") and Shields.sharp("orb") and not Shields.sharp("orb"), "one critical, and only one")
	await t.step(60)
	# your shape in the steam: they go for it, and what they throw is lost in it
	_clean()
	await t.step(2)
	e = _doll(Vector2(150, 0))
	var z := _doll(Vector2(170, 0), "boss")
	await t.step(2)
	_raise("steam", .02)
	Combat.blocked("fire", "orb", "", {"x": P.x + 50, "y": P.y, "vx": -300.0, "vy": 0.0, "dmg": 5.0, "r": 8.0})
	var was := P.position
	P.position += Vector2(0, 100)
	await t.step(10)
	t.check(is_same(Shields.bait(e, P), Shields.decoy.body) and is_same(Shields.bait(z, P), Shields.decoy.body), "they go for your shape")
	Run.PR.append(Spells.proj({"team": "enemy", "x": was.x + 60, "y": was.y, "vx": -300.0, "vy": 0.0, "life": 1.0, "el": "fire", "dmg": 5.0}))
	await t.step(12)
	t.check(Run.PR.is_empty(), "what they throw at it is lost")
	await t.step(95)
	t.check(is_same(Shields.bait(e, P), Shields.decoy.body) and is_same(Shields.bait(z, P), P), "a master, half as long")
	await t.step(120)
	t.check(Shields.decoy.is_empty(), "and it is gone")
	# ice of yours underfoot
	_clean()
	await t.step(2)
	e = _doll(Vector2(65, 0))
	Shields.ice.append({"p": e.position, "R": 44.0, "t": 0.0, "storey": 0, "seed": 1})
	await t.step(4)
	t.check(e.has_meta("glide"), "they slip on it")
	await t.step(185)
	t.check(not e.has_meta("glide") and Shields.ice.is_empty(), "three seconds")


# ---- how it feels

func _s_feel() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(2)
	var e := _doll(Vector2(60, 0))
	await t.step(2)
	Shields.streak = 0
	_raise("frost", .3)
	_strike(e)
	t.check(Run.hitstop <= 0 and Shields.streak == 0 and Shields.white <= 0, "in time: no pause")
	await t.step(60)
	for i in 5:
		_raise("frost", .02)
		_strike(e)
		if i == 0: t.check(Run.hitstop > .05 and e.modulate.r > 1, "perfect: a pause, and the frame of the impact")
		if i == 0:
			Run.hitstop = 0.0
			_strike(e)
			t.check(Run.hitstop <= 0, "only for the first of several")
		await t.step(60)
	t.check(Shields.streak >= 5 and Shields.NOTES[mini(Shields.streak, 3)] == Shields.NOTES[3], "a note higher each time, up to four")
	t.check(e.modulate == Color.WHITE, "and it has its colour back")
	Combat.hit_player(1, "", "strike", {"x": P.x, "y": P.y})
	t.check(Shields.streak == 0, "struck, back to the first")
	Shields._nudge = [.08, Vector2.RIGHT]
	t.check(Shields.look_away().length() > 3, "the view goes a little that way")
	Save.settings.shake = false
	t.check(Shields.look_away() == Vector2.ZERO, "unless you don't want it to")
	Save.settings.shake = true


## The page of one in the book, their texts, and the options.
func _s_book() -> void:
	await _open()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 999999
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	Rules.invalidate()
	for el in MagicData.ELS + MagicData.LATE:
		Spellbook.make(el, "shield")
		var d: Dictionary = ShieldData.KINDS[el]
		t.check(TranslationServer.translate(d.desc) != d.desc and ResourceLoader.exists("res://assets/spells/%s-shield.png" % el), "%s: its text" % el)
	Save.d.slots[0] = {"el": "fire", "form": "shield", "inf": null, "carry": []}
	Save.d.slots[1] = {"el": "frost", "form": "shield", "inf": null, "carry": []}
	var b: Book = t.main.book
	b.open_section("spells", "make")
	await t.step(30)
	await t.shot("shield-book.png")
	b.close()
	await t.step(40)
	t.main.menus.show()
	t.main.menus.show_view("options")
	await t.step(10)
	for q in t.main.menus.find_children("*", "ScrollContainer", true, false): q.scroll_vertical = 0
	await t.step(4)
	await t.shot("shield-options.png")


# ---- from the bar

func _s_keys() -> void: await _barred(["fire", "water", "earth", "wind", "lightning", "steel"])
func _s_keys2() -> void: await _barred(["plant", "frost", "sand", "steam", "light", "dark"])


func _barred(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 999999
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	Rules.invalidate()
	for el in some:
		_clean()
		var foe := _foe("pebble", Vector2(150, 0), "normal")
		foe.aggro = true
		Save.d.slots[0] = {"el": el, "form": "shield"}
		var stopped := 0
		for i in 420:
			P.hp = P.max
			P.mana = P.max_mana
			foe.hp = maxf(foe.hp, 500)
			Run.cds[0] = 0.0
			_point(foe.position - P.position)
			var close := Run.PR.any(func(p): return p.team == "enemy" and Vector2(p.x, p.y).distance_to(P.position) < 110)
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [close, false, false, false], "aim": foe.position}
			await t.step(1)
			for w in Run.SHIELDS: stopped = maxi(stopped, w.hits.size())
			if stopped > 0 and i > 200: break
		t.main.world.test_input = {}
		t.check(stopped > 0, "%s, from the bar: a real stone stopped" % el)
		t.check(Icons.of_spell(el, "shield") != null and Spellbook.title(el, "shield") != "", "its picture and its name: %s" % Spellbook.title(el, "shield"))
		await t.step(40)
		foe.hp = 0


func _s_fast() -> void:
	await _open()
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(2)
		var e := _doll(Vector2(60, 0))
		await t.step(2)
		_raise(el, .02)
		OrbFX.spent = 0
		_strike(e)
		await t.step(8)
		var from := Time.get_ticks_usec()
		var n := 24
		await t.step(n)
		var ms := OrbFX.spent / 1000.0 / n
		t.check(ms < 6, "%s: %.2f ms a frame drawn (%.1f in all)" % [el, ms, (Time.get_ticks_usec() - from) / 1000.0 / n])


# ---- filmed: in time, a shot, perfect, and a perfect shot

func _movie(el: String) -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 250
	var c := P.position
	var cam := _camera(c, 2.6)
	var type := "pebble" if el != "wind" else "pebble"
	var last := 0
	var n := 0
	for act in 4:
		var pf := act >= 2
		var shot := act % 2 == 1
		_clean()
		Shields.streak = 0
		P.position = c
		P.hp = P.max * .6
		_point(Vector2(60, 200) if el == "wind" else Vector2(200, 0))
		var e := _doll(Vector2(215, 0) if shot else Vector2(64, 0))
		var others := [_doll(Vector2(150, -72)), _doll(Vector2(185, 70))] if el in ["lightning", "light", "fire"] and pf else [_doll(Vector2(-170, 0))] if el == "wind" and shot else []
		await t.step(4)
		var home := e.position
		var secs := 3.6 if el in ["steam", "sand"] and pf else 2.7 if pf else 2.2
		for i in int(secs * 30):
			for sub in 2:
				var f := i * 2 + sub
				if f == 14: _raise(el, .0)
				if f == 14 and shot: _bolt(e, "fire", 20.0, 0.0, 180.0 if not pf else 90.0)
				if f == 14 and shot and not pf: pass
				if not shot and f == (18 if pf else 34): _strike(e)
				if el == "sand" and f in ([96, 140] if pf else [96]): Combat.hit_player(5, "", "strike", {"x": P.x - 60, "y": P.y + (30 if f == 96 else -50)})
				for q in [e] + others: if is_instance_valid(q): q.hp = 99999.0
				if el == "steam" and f > 24 and f < 90: P.position += Vector2(-.45, .55)
				cam.global_position = c + Vector2(70, 0) if el != "wind" else c + Vector2(20, 0)
				cam.reset_smoothing()
				Run.TX.clear()
				await t.step(1)
				if Run.hitstop > 0 or Shields.white > 0:
					t.main.get_viewport().get_texture().get_image().save_jpg("%s/shield-%s-%03d.jpg" % [LOOK, el, n], .92)
					n += 1
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/shield-%s-%03d.jpg" % [LOOK, el, n], .92)
			n += 1
	t.check(true, "%s: filmed, %d frames" % [el, n])

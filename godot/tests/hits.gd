extends RefCounted
## Where blows land (v0.153): node tools/godot/test.mjs hits <part>

const PARTS := ["table", "people", "you", "line", "look"]
const FOES := ["bandit", "thug", "archer", "assassin", "banditchief", "cultist"]
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	Hits.show = false


func _start() -> void:
	await t.from_save("late", "marsh", Vector2(93.4, 67.6) * 48, {"seals": []})
	for e in Run.E: e.hp = 0
	await t.step(4)
	Run.banner.t = 0.0
	Run.fade = 0.0


## One of them, still, looking east, its picture drawn.
func _one(person: String, off := Vector2(150, 0), tier := "normal") -> Enemy:
	var id := ""
	for table: Dictionary in [WorldData.ENEMIES, BanditData.KINDS, DoorData.FOES, BeaconData.FOES]:
		for k in table: if id == "" and table[k].get("person", "") == person: id = k
	var e := Enemy.make(id, t.player().position + off, 3, tier)
	t.main.world.add_creature(e)
	e.hp = 9999.0
	e.max = 9999.0
	e.stun = 999.0
	return e


## An orb of yours that stays where it is put, for one frame.
func _orb(p: Vector2, r := 5.0) -> void:
	Run.PR.append(Spells.proj({"team": "player", "x": p.x, "y": p.y, "vx": .01, "vy": 0.0, "life": .05, "el": "earth", "form": "orb", "dmg": 10.0, "r": r, "sr": 0.0}))
	await t.step(6)


## Every picture has its zone, and the zone is on what is drawn.
func _table() -> void:
	for f in DirAccess.get_files_at("res://assets/people/foes"):
		if not f.ends_with(".png.import"): continue
		var n := "people/foes/" + f.trim_suffix(".png.import")
		if not Hits.table().has(n):
			t.check(false, "%s has a zone" % n)
			continue
	var worst := 1.0
	for n: String in Hits.table():
		var tx = null
		for end in [".png", ".webp"]: if tx == null and ResourceLoader.exists("res://assets/" + n + end): tx = load("res://assets/" + n + end)
		t.check(tx != null, "%s is still there" % n)
		if tx == null: continue
		var im: Image = tx.get_image()
		if im.is_compressed(): im.decompress()
		var inside := 0
		var solid := 0
		for c in Hits.table()[n]:
			for i in 60:
				var p: Vector2 = Vector2(c[0], c[1]) + Vector2.from_angle(i * 2.4) * c[2] * sqrt((i + .5) / 60)
				inside += 1
				if Rect2i(Vector2i.ZERO, im.get_size()).has_point(Vector2i(p)) and im.get_pixelv(Vector2i(p)).a > .4: solid += 1
		var k := float(solid) / maxi(1, inside)
		worst = minf(worst, k)
		if k < .8 and not n.contains("arrow"): t.check(false, "%s: only %d%% of its zone is on it" % [n, k * 100])
	t.check(true, "%d pictures; the worst zone is %d%% on its drawing" % [Hits.table().size(), worst * 100])


func _people() -> void:
	await _start()
	for who in ["bandit", "thug", "archer", "assassin", "chief", "cultist", "lookout", "rook", "lisle", "smuggler"]:
		var e := _one(who)
		await t.step(4)
		t.check(Hits.shaped(e), "%s: hit where it is drawn (%d parts)" % [who, e.hits.size()])
		e.hp = 0
		await t.step(2)
	var e := _one("assassin")
	await t.step(4)
	# it looks at you (west): forward is -x, its hands at its two sides, the daggers ahead of them
	var fwd := e.position.direction_to(t.player().position)
	var side := fwd.orthogonal()
	var hand := e.position + side * 14.5 + fwd * 8
	t.check(e.position.distance_to(hand) > e.r + 2, "its hand is out of its old circle")
	var was := e.hp
	await _orb(hand, 3)
	t.check(e.hp < was, "struck in the hand, it is hurt")
	was = e.hp
	await _orb(e.position + side * 19 + fwd * 22, 3)
	t.check(e.hp == was, "a blow on the dagger's point does nothing")
	was = e.hp
	await _orb(e.position + side * 6, 14)
	var once := was - e.hp
	was = e.hp
	await _orb(hand, 3)
	t.check(absf((was - e.hp) - once) < once * .35, "touching several parts hurts once: %.1f and %.1f" % [once, was - e.hp])
	e.hp = 0
	var big := _one("thug", Vector2(150, 0), "elite")
	var small := _one("thug", Vector2(150, 90))
	await t.step(4)
	t.check(big.hits_out > small.hits_out * 1.2, "a bigger one is hit in more place")


func _you() -> void:
	await _start()
	var P: Player = t.player()
	P.iframes = 0
	var a := P.facing()
	t.check(Hits.yours().size() == 4, "you have your shape")
	var at := func(x: float, y: float) -> Vector2: return P.position + Vector2(x, y).rotated(a)
	var s: Vector2 = at.call(15, 5)
	t.check(Hits.you_touch(s.x, s.y, 0), "your shoulder counts")
	s = at.call(0, 21)
	t.check(not Hits.you_touch(s.x, s.y, 2), "your cape doesn't")
	s = at.call(17, -12)
	t.check(not Hits.you_touch(s.x, s.y, 2), "nor your hands")
	var wide := 0.0
	for x in 40: if Hits.you_touch(at.call(x, 5).x, at.call(x, 5).y, 0): wide = x
	t.check(wide < 18, "you are %.0f to each side" % wide)
	var hp := P.hp
	Run.PR.append(Spells.proj({"team": "enemy", "x": at.call(16, 5).x, "y": at.call(16, 5).y, "vx": .01, "vy": 0.0, "life": .2, "el": "earth", "form": "orb", "dmg": 5.0, "r": 4.0}))
	await t.step(4)
	t.check(P.hp < hp, "an orb on your shoulder hurts you")


func _line() -> void:
	await _start()
	var e := _one("chief")
	await t.step(4)
	var P := e.position
	var top := 0.0
	for q in e.hits: top = maxf(top, q[0].y + q[1])
	t.check(Hits.along(e, P.x - 100, P.y + top - 1, P.x + 100, P.y + top - 1, .5) > 0, "a line that grazes its shoulder touches it")
	t.check(Hits.along(e, P.x - 100, P.y + top + 3, P.x + 100, P.y + top + 3, .5) < 0, "and one just past it doesn't")
	var s := Hits.along(e, P.x - 100, P.y, P.x + 100, P.y, 5)
	t.check(s > 60 and s < 130, "it says how far along: %.0f" % s)
	t.check(Hits.front(e, P.x - 20, P.y, Vector2.RIGHT, 14, 50) and not Hits.front(e, P.x - 60, P.y, Vector2.RIGHT, 14, 50), "a wave reaches it when its front does")
	Hits.on = false
	t.check(Hits.touch(e, P.x + e.r + 4, P.y, 5) and not Hits.touch(e, P.x + e.r + 6, P.y, 5), "off, it is a circle as before")
	Hits.on = true
	e.hits = []
	t.check(Hits.touch(e, P.x + e.r + 4, P.y, 5) and not Hits.touch(e, P.x + e.r + 6, P.y, 5), "who has no zone is a circle too")


func _look() -> void:
	await _start()
	var i := 0
	for who in ["bandit", "thug", "archer", "assassin", "chief", "cultist", "lookout", "rook", "lisle", "smuggler"]:
		_one(who, Vector2(-240 + (i % 5) * 110, -110 if i < 5 else 90), "elite" if i == 4 else "normal")
		i += 1
	Hits.show = true
	await t.step(8)
	await t.shot("hits-people.png")
	Hits.show = false

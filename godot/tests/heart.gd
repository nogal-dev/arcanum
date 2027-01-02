extends RefCounted
## v0.90: the Stoneheart's fight, in its hall under the slab. One part alone: node tools/godot/test.mjs heart <part>

const PARTS := ["hall", "armour", "roof", "you", "slab", "missed", "call", "fed", "end"]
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
			main.world.test_input = {}


func _sq(x: float, y: float) -> Vector2: return Vector2(x, y) * 48


## In front of it, awake, without its pebbles; you can't fall.
func _go(p: Vector2, hp := 1.0) -> Enemy:
	main.world.test_input = {}
	await t.from_save("late", "deepboss", p, {"deep": {"done": ["balance", "props", "track", "golems"]}})
	for e in Run.E:
		if e.trouble == "" and e.def.id == "pebble": e.hp = 0
	await t.step(2)
	Run.banner.t = 0.0
	var e: Enemy = DeepHeart.w.e
	if e != null:
		e.hp = e.max * hp
		e.aggro = hp < 1
	return e


func _until(cond: Callable, frames: int, keep := true) -> bool:
	for i in frames:
		if keep: Run.P.hp = Run.P.max
		if cond.call(): return true
		await t.step(1)
	return cond.call()


func _hurt(e: Enemy, el := "frost") -> float:
	var was := e.hp
	var mods: Dictionary = Rules.mods_for(el, "orb")
	mods.crit = 0.0
	mods.tier = 0
	Combat.hit_enemy(e, 100.0, el, mods, {"form": "orb", "no_status": true, "no_proc": true})
	return was - e.hp


func _hall() -> void:
	var e: Enemy = await _go(_sq(23, 43))
	t.check(e != null and DeepHeart.is_it(e) and e.r == HeartData.R, "it waits in the middle")
	t.check(not e.aggro, "asleep while you come in")
	for q in HeartData.HOOKS: t.check(not Run.zone.bad_step(_sq(q[0], q[1]) + (_sq(23, 23) - _sq(q[0], q[1])).normalized() * 80, 20), "you can reach a hook")
	# (beside the chest that stands in the middle of the way since v0.125)
	main.world.player.position.x -= 90
	main.world.test_input = {"move": Vector2.UP, "slots": [false, false, false, false], "aim": _sq(23, 23)}
	t.check(await _until(func(): return e.aggro, 700), "it wakes as you walk in")
	main.world.test_input = {}
	await t.step(20)
	await t.shot("v090-hall.png")


func _armour() -> void:
	var e: Enemy = await _go(_sq(23, 29))
	var shut := _hurt(e)
	e.stun = 1.0
	var stunned := _hurt(e)
	DeepHeart._wide(6.0)
	var wide := _hurt(e)
	t.check(stunned > shut * 3 and wide > stunned * 1.3, "shut, stunned, broken: %d, %d, %d" % [shut, stunned, wide])
	DeepHeart.w.wide = 0.0
	DeepHeart.w.stomp = 99.0
	e.stun = 0.0
	var worst := 0.0
	for k in 14:
		e.stun = 0.0
		worst = maxf(worst, _hurt(e))
		await t.step(50)
		Run.P.hp = Run.P.max
	t.check(worst < shut * 1.6, "it doesn't open by itself")


## It stomps, the roof cracks between you two, and standing beyond the mark brings it under.
func _roof() -> void:
	var e: Enemy = await _go(_sq(23, 30))
	DeepHeart.w.stomp = .5
	t.check(await _until(func(): return DeepHeart.w.raise > 0, 200), "it raises its arms")
	await t.step(40)
	await t.shot("v090-stomp.png")
	t.check(await _until(func(): return not DeepHeart.w.marks.is_empty(), 200), "the roof cracks")
	var m: Dictionary = DeepHeart.w.marks[0]
	Run.P.position = m.p + (m.p - e.position).normalized() * 150
	var hp := e.hp
	await t.step(150)
	await t.shot("v090-mark.png")
	t.check(await _until(func(): return DeepHeart.w.wide > 0, 200), "it walks under it after you, and breaks open")
	t.check(e.hp < hp and e.stun > 1, "hurt and stunned")
	await t.step(12)
	await t.shot("v090-open.png")
	t.check(DeepHeart.w.piles.size() == 1, "the stones stay there")
	t.check(await _until(func(): return DeepHeart.w.wide <= 0, 500), "and its armour closes again")


func _you() -> void:
	await _go(_sq(23, 36))
	DeepHeart._mark(Run.P.position)
	var p: Vector2 = Run.P.position
	Run.P.hp = Run.P.max
	await _until(func():
		Run.P.position = p
		return DeepHeart.w.marks.is_empty(), 400)
	Run.P.hp = Run.P.max
	DeepHeart._mark(p)
	DeepHeart.w.marks[0].t = .02
	Run.PR.clear()
	await t.step(3)
	t.check(Run.P.hp < Run.P.max * .85, "under it yourself, it hurts (%d of %d)" % [Run.P.hp, Run.P.max])


## The hooks go with any magic; the last one with it in the middle.
func _slab() -> void:
	var e: Enemy = await _go(_sq(23, 40))
	for i in 3:
		Run.P.position = _sq(HeartData.HOOKS[i][0], HeartData.HOOKS[i][1]) + Vector2(0, 120)
		for k in 6:
			if DeepHeart.w.hooks[i].e == null: break
			Combat.hit_enemy(DeepHeart.w.hooks[i].e, 10, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
			await t.step(40)
			Run.P.hp = Run.P.max
	t.check(DeepHeart.w.left == 1, "three hooks off, two blows each (%d left)" % DeepHeart.w.left)
	e.position = _sq(23, 24)
	Run.P.position = _sq(23, 31.4)
	e.stun = 3.0
	await t.step(30)
	await t.shot("v090-lean.png")
	var hp := e.hp
	DeepHeart._unhook(DeepHeart.w.hooks[3])
	e.stun = 3.0
	await t.step(70)
	await t.shot("v090-drop.png")
	t.check(await _until(func(): return DeepHeart.w.fell, 100), "the last one, and down it comes")
	t.check(e.hp < hp - e.max * .18 and DeepHeart.w.wide > 8, "on it: %d%% of its health" % roundi((hp - e.hp) / e.max * 100))
	await t.step(60)
	await t.shot("v090-fell.png")


func _missed() -> void:
	var e: Enemy = await _go(_sq(23, 40))
	e.position = _sq(35, 27)
	Run.P.position = _sq(38, 27)
	var hp := e.hp
	for h in DeepHeart.w.hooks.duplicate(): DeepHeart._unhook(h)
	await _until(func():
		e.position = _sq(35, 27)
		return DeepHeart.w.fell, 200)
	t.check(e.hp == hp and DeepHeart.w.wide <= 0, "nowhere near, it is wasted")


## Near the end it calls the stones: break them, and it is bare.
func _call() -> void:
	var e: Enemy = await _go(_sq(23, 34), .34)
	t.check(await _until(func(): return DeepHeart.w.call.get("there", false), 600), "it goes to the middle")
	Run.P.position = _sq(23, 30)
	await _until(func(): return DeepHeart.w.stones.size() >= 5, 300)
	await t.shot("v090-call.png")
	t.check(DeepHeart.w.stones.size() >= 5, "stones come from all sides")
	t.check(e.position.distance_to(_sq(23, 23)) < 6, "it stands still")
	var broke := 0
	for k in 1500:
		if DeepHeart.w.call.is_empty(): break
		Run.P.hp = Run.P.max
		if k % 20 == 0 and not DeepHeart.w.stones.is_empty():
			Combat.hit_enemy(DeepHeart.w.stones[0].e, 10, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
			broke += 1
		await t.step(1)
	t.check(broke >= 6 and DeepHeart.w.wide > 5, "broken in time, it is bare (%d)" % broke)
	t.check(DeepHeart.w.rest > 10, "and needs a while to call again")


func _fed() -> void:
	var e: Enemy = await _go(_sq(23, 38), .3)
	await _until(func(): return DeepHeart.w.call.get("there", false), 600)
	var hp := e.hp
	t.check(await _until(func(): return DeepHeart.w.call.is_empty(), 1800), "left alone, they all arrive")
	t.check(e.hp > hp + e.max * .1 and DeepHeart.w.wide <= 0, "and mend it")
	# the slab, on it as it calls
	DeepHeart.w.rest = .1
	t.check(await _until(func(): return DeepHeart.w.stones.size() > 3, 1200), "it calls again")
	for h in DeepHeart.w.hooks.duplicate(): DeepHeart._unhook(h)
	await _until(func(): return DeepHeart.w.fell, 200)
	t.check(DeepHeart.w.wide > 8 and DeepHeart.w.call.is_empty() and DeepHeart.w.stones.is_empty(), "the slab stops it, stones and all")


func _end() -> void:
	var e: Enemy = await _go(_sq(23, 32))
	e.aggro = true
	DeepHeart._mark(_sq(30, 30))
	Combat.deal(e, e.max * 9, Color.WHITE, true)
	await t.step(5)
	t.check(DeepHeart.w.dead and DeepHeart.w.marks.is_empty(), "down, and nothing more falls")
	t.check(Save.d.seals.has("stone"), "the Seal of Stone")
	await t.step(60)
	await t.shot("v090-dead.png")
	Run.P.position += Vector2(70, 0)      # (round the chest)
	main.world.test_input = {"move": Vector2.DOWN, "slots": [false, false, false, false], "aim": _sq(23, 60)}
	t.check(await _until(func(): return Run.zone.id == "deep1", 900), "out by the way you came")
	main.world.test_input = {}
	await t.step(5)
	t.check(Run.P.position.distance_to(_sq(60, 40.6)) < 40, "beside the slab")
	var n: int = Deep.w.beats
	await t.step(400)
	t.check(Deep.w.beats == n, "where nothing beats any more")
	Run.P.position = _sq(60, 40.6)
	await t.step(3)
	t.check(Run.talk_to == "deep:down", "you can go down again")
	await t.tap("interact")
	await t.step(5)
	t.check(Run.zone.id == "deepboss" and DeepHeart.w.dead and not Run.E.any(func(x): return x.tier == "boss"), "to a hall that lies still")

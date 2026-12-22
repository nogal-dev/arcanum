extends RefCounted
## v0.77: the Ember Forge of our own, floors 1 and 2. Every mould can be cast by the pour alone and by fire alone;
## sluices, the lever, the plug, the river, the hammers, the lift, creatures' fire, the waystone.
## Run one part alone: node tools/godot/test.mjs forge <part>

const PARTS := ["layout", "pour", "light", "bridge", "heavy", "plug", "hammers", "foe", "lift", "waystone", "secret", "patches", "look"]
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


func _sq(x: float, y: float) -> Vector2: return Vector2(x, y) * ForgeData.T


func _go(zone: String, p: Vector2, forge := {}) -> void:
	await t.from_save("late", zone, p, {"forge": forge.duplicate(true)})
	for e in Run.E:
		if e.trouble == "": e.hp = 0
	await t.step(2)
	Run.banner.t = 0.0


func _until(cond: Callable, frames: int) -> bool:
	for i in frames:
		if cond.call(): return true
		await t.step(1)
	return cond.call()


func _fire(at: Vector2, form := "ball") -> void:
	Save.d.slots[0] = {"el": "fire", "form": form, "inf": null, "carry": []}
	Rules.invalidate()
	Run.cds[0] = 0
	Run.P.mana = Run.P.max_mana
	Spells.cast_slot(0, at.x, at.y)


## Packs, arrivals and pieces stand on open floor, and everything can be reached on foot.
func _layout() -> void:
	for n in [1, 2]:
		var f: Dictionary = Forge.F(n)
		await t.from_save("late", f.zone, _sq(28, 39) if n == 1 else _sq(8, 25), {"forge": {"cast": ["2:0"]} if n == 2 else {}})
		await t.step(2)
		var z: Zone = Run.zone
		var bad: Array = Run.E.filter(func(e): return e.trouble == "" and z.bad_step(e.position, e.r))
		t.check(bad.is_empty(), "floor %d: every creature stands on open floor (%s)" % [n, bad.map(func(e): return e.position / 48)])
		t.check(not z.bad_step(Run.P.position, Run.P.r), "and you arrive on open floor")
		var seen := {}
		var open := [Vector2i(Run.P.position / 24)]
		seen[open[0]] = true
		while not open.is_empty():
			var c: Vector2i = open.pop_back()
			for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var q: Vector2i = c + d
				if seen.has(q) or q.x < 0 or q.y < 0 or q.x * 24 > z.size.x or q.y * 24 > z.size.y: continue
				if z.bad_step((Vector2(q) + Vector2(.5, .5)) * 24, 12): continue
				seen[q] = true
				open.append(q)
		var spots := {"down": f.down.at, "sluice": f.gates[0].at, "lever": [f.furnace.lever[0], f.furnace.lever[1] + 1]}
		for k in spots: t.check(seen.has(Vector2i(Forge.at(spots[k]) / 24)), "floor %d: you can walk to the %s" % [n, k])


func _pour() -> void:
	await _go("forge1", _sq(29, 19.2))
	t.check(not Forge.lift_free(1), "the lift is held")
	t.check(Run.talk_to == "sluice:0", "by the sluice (%s)" % Run.talk_to)
	Forge.call_pour()
	await _until(func(): return not Forge.w.pour.is_empty(), 200)
	Run.P.position = _sq(28, 16)
	await _until(func(): return Forge.w.pour.is_empty(), 900)
	t.check(not Forge.cast_done(1, 0), "as you find it, the pour runs to the slag pit")
	Run.P.position = _sq(29, 19.2)
	await t.step(3)
	await t.tap("interact")
	t.check(Forge.gate_out(1, 0) == 1, "the interact button turns the sluice")
	Run.P.position = _sq(16, 9.8)
	await t.step(3)
	t.check(Run.talk_to == "lever", "by the lever (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Forge.w.next <= ForgeData.WARN, "the lever calls the pour")
	Run.P.position = _sq(33, 20.5)
	await _until(func(): return Forge.running().size() >= 4, 500)
	await t.step(20)
	await t.shot("v077-pour.png")
	var hp: float = Run.P.hp
	Run.P.position = _sq(33, 18)
	await t.step(5)
	t.check(Run.P.hp < hp, "the running metal burns you")
	Run.P.position = _sq(36, 14)
	t.check(await _until(func(): return Forge.lift_free(1), 600), "it fills the mould: the counterweight is cast and the lift freed")
	await t.shot("v077-cast.png")


func _light() -> void:
	await _go("forge1", _sq(40, 15))
	Forge.w.next = 999.0
	_fire(Forge.w.moulds[0].e.position)
	t.check(await _until(func(): return Forge.lift_free(1), 300), "one ball of fire on the light mould frees the lift, with no pour at all")
	await _go("forge1", _sq(40, 15))
	Forge.w.next = 999.0
	Save.d.slots[0] = {"el": "water", "form": "ball", "inf": null, "carry": []}
	Rules.invalidate()
	Run.cds[0] = 0
	Spells.cast_slot(0, Forge.w.moulds[0].e.x, Forge.w.moulds[0].e.y)
	await t.step(60)
	t.check(Forge.w.moulds[0].c <= 0, "water does nothing to it")


func _heavy() -> void:
	await _go("forge2", _sq(36, 16))
	Forge.w.next = 999.0
	var m: Dictionary = Forge.w.moulds[0]
	_fire(m.e.position)
	await t.step(60)
	t.check(not Forge.cast_done(2, 0) and m.set < 0, "one ball on the bridge's mould only reddens it (heat %.1f)" % m.c)
	await t.step(120)
	t.check(m.c <= .01, "and it goes cold again")
	Save.d.slots[0] = {"el": "fire", "form": "beam", "inf": null, "carry": []}
	Rules.invalidate()
	main.world.test_input = {"move": Vector2.ZERO, "slots": [true, false, false, false], "aim": m.e.position}
	var frames := 0
	while m.set < 0 and frames < 400:
		Run.P.mana = Run.P.max_mana
		await t.step(1)
		frames += 1
	main.world.test_input = {}
	t.check(m.set >= 0, "a held beam melts it in %.1f s" % (frames / 60.0))
	t.check(await _until(func(): return Forge.cast_done(2, 0), 300), "and it sets: a bridge by fire alone")


func _bridge() -> void:
	await _go("forge2", _sq(36.5, 13.5))
	Forge.w.next = 999.0
	var P: Player = Run.P
	main.world.test_input = {"move": Vector2.RIGHT, "slots": [false, false, false, false], "aim": _sq(50, 13)}
	await t.step(90)
	t.check(P.position.x < 38 * 48, "without a bridge the lava stops you: x %.1f" % (P.position.x / 48))
	main.world.test_input = {}
	P.position = _sq(34, 11)
	Forge.turn_gate(0)
	Forge.call_pour()
	t.check(await _until(func(): return Forge.cast_done(2, 0), 1500), "the sluice toward it: the pour alone casts the bridge")
	await t.shot("v077-bridge.png")
	await _until(func(): return Forge.w.pour.is_empty(), 600)
	P.position = _sq(36.5, 13.5)
	main.world.test_input = {"move": Vector2.RIGHT, "slots": [false, false, false, false], "aim": _sq(50, 13)}
	await t.step(150)
	t.check(P.position.x > 44 * 48, "and you cross it: x %.1f" % (P.position.x / 48))
	main.world.test_input = {}


func _plug() -> void:
	await _go("forge2", _sq(22, 34), {"gates": {"2:0": 2}})
	Forge.w.next = .1
	await _until(func(): return Forge.w.plugs[0].pours == 1, 900)
	t.check(not Forge.plug_gone(2, 0), "the slag plug holds the first pour")
	await t.shot("v077-plug.png")
	await _until(func(): return Forge.w.pour.is_empty(), 600)
	Forge.w.next = .1
	t.check(await _until(func(): return Forge.plug_gone(2, 0), 900), "the second melts it")
	t.check(await _until(func(): return Forge.cast_done(2, 1), 3000), "and the second bridge can be cast")
	await _go("forge2", _sq(26, 35))
	Forge.w.next = 999.0
	for i in 5:
		_fire(Forge.w.plugs[0].e.position)
		await t.step(24)
	t.check(Forge.plug_gone(2, 0), "quick blows of fire melt it too")


func _hammers() -> void:
	await _go("forge2", _sq(48.5, 13.5), {"cast": ["2:0"]})
	var hp: float = Run.P.hp
	t.check(await _until(func(): return Run.P.hp < hp, 300), "a hammer crushes whoever stands under it (%.0f of %.0f)" % [hp - Run.P.hp, Run.P.max])
	Run.P.hp = Run.P.max
	Run.P.position = _sq(50.5, 13.5)
	hp = Run.P.hp
	await t.step(230)
	t.check(Run.P.hp >= hp, "between two of them you are safe")
	await t.shot("v077-hammers.png")


func _foe() -> void:
	await _go("forge1", _sq(40, 14))
	Forge.w.next = 999.0
	Run.PR.append(Spells.proj({"team": "enemy", "x": 40 * 48.0, "y": 13 * 48.0, "vx": 0.0, "vy": -300.0, "life": 1.0, "el": "fire", "form": "ball", "dmg": 1.0, "r": 7.0, "child": true}))
	t.check(await _until(func(): return Forge.lift_free(1), 300), "a creature's fire that misses you casts the light mould")


func _lift() -> void:
	await _go("forge1", _sq(48, 19))
	await t.step(100)
	t.check(Run.zone.id == "forge1", "held, the lift doesn't move")
	await _go("forge1", _sq(48, 19), {"cast": ["1:0"]})
	Run.P.position = _sq(44, 19)
	await t.step(3)
	Run.P.position = _sq(48, 19)
	t.check(await _until(func(): return Run.zone.id == "forge2", 200), "free, it takes you down to the foundry")
	await t.step(120)
	t.check(Run.zone.id == "forge2", "and leaves you there until you step off")
	Run.P.position = _sq(8, 25.5)
	await t.step(3)
	Run.P.position = _sq(8, 22)
	t.check(await _until(func(): return Run.zone.id == "forge1", 200), "stand on it again and it takes you back up")
	await _go("forge2", _sq(60, 23))
	await t.step(3)
	Run.P.position = _sq(64, 23)
	t.check(await _until(func(): return Run.zone.id == "forge3", 200), "the foundry's lift goes on down")


func _waystone() -> void:
	await _go("forge1", _sq(31.5, 38.6))
	await t.step(5)
	t.check(Forge._d().way.get("zone", "") == "forge1", "the waystone wakes")
	Run.P.hp = 0
	t.check(await _until(func(): return Run.mode == "play" and Run.P.hp > 0, 400) and Run.zone.id == "forge1", "falling, you come back to it")


## Conjure an element at the broken channel, with the real keys.
func _conjure(el: String) -> void:
	Run.P.mana = Run.P.max_mana
	Conjure.open()
	Run.conj.verb = "create"
	for i in Conjure.wheel().size():
		if Conjure.element() == el: break
		Conjure.turn(1)
	t.check(Conjure.element() == el, "the book is open at %s" % el)
	Conjure.press()
	await t.step(130)
	Conjure.close()


func _secret() -> void:
	await _go("forge2", _sq(23, 12))
	var ch: Dictionary = RuneData.CHESTS.filter(func(c): return c.id == "forge")[0]
	t.check(Run.zone.blocks_magic(_sq(32, 7.7), 5), "the hidden door is a wall")
	Forge.w.next = .1
	t.check(await _until(func(): return Forge.spills().size() > 0, 900), "as you find it, the pour spills at the broken channel")
	await t.step(60)
	await t.shot("v0771-spill.png")
	Run.P.hp = Run.P.max
	Run.P.position = _sq(26, 11)
	await t.step(5)
	t.check(Run.P.hp < Run.P.max, "the spilt metal burns you")
	Run.P.position = _sq(23, 12)
	await _until(func(): return Forge.w.pour.is_empty(), 600)
	t.check(not Forge.fed(2, 0), "and the furnace beyond stays empty")
	Forge.w.next = 999.0
	Run.P.position = _sq(22.5, 5)
	for i in 6:
		_fire(Forge.w.feeds[0].e.position)
		await t.step(24)
	t.check(Forge.w.feeds[0].c > 1 and not Forge.fed(2, 0), "fire only warms it (heat %.1f)" % Forge.w.feeds[0].c)
	Run.P.position = _sq(23, 12)
	await _conjure("steel")
	t.check(Forge.mended(2, 0), "steel conjured at the gap makes the channel whole")
	await t.shot("v0771-mended.png")
	Forge.w.next = .1
	t.check(await _until(func(): return Forge.fed(2, 0), 900), "now the pour gets to the second furnace")
	await t.step(150)
	t.check(not Run.zone.blocks_magic(_sq(32, 7.7), 5), "and the hidden door is open")
	await t.shot("v0771-open.png")
	await _until(func(): return Forge.w.pour.is_empty(), 600)
	Run.P.position = _sq(32, 10)
	main.world.test_input = {"move": Vector2.UP, "slots": [false, false, false, false], "aim": _sq(32, 3)}
	t.check(await _until(func(): return Run.P.position.y < 5.5 * 48, 200), "you walk into the room")
	main.world.test_input = {}
	Run.P.position = Vector2(ch.x, ch.y + 50)
	await t.step(3)
	t.check(Run.talk_to == "chest:forge", "to its chest (%s)" % Run.talk_to)
	await t.shot("v0771-room.png")
	await t.tap("interact")
	t.check(Chests.opened("forge"), "which opens")
	await _go("forge2", _sq(23, 12), {"mended": ["2:0"], "fed": ["2:0"]})
	t.check(not Run.zone.blocks_magic(_sq(32, 7.7), 5), "coming back, it is still open")


func _patches() -> void:
	for el in ["earth", "frost"]:
		await _go("forge2", _sq(23, 12))
		Forge.w.next = 999.0
		await _conjure(el)
		t.check(Forge.w.patch.get(0, "") == el and not Forge.mended(2, 0), "%s fills the gap" % el)
		await t.shot("v0771-patch-%s.png" % el)
		Forge.w.next = .1
		t.check(await _until(func(): return Forge.spills().size() > 0, 900) and Forge.w.patch.is_empty(), "but it doesn't outlast the first pour")
	await _go("forge2", _sq(23, 12))
	await _conjure("water")
	t.check(Forge.w.patch.is_empty() and not Forge.mended(2, 0), "water answers nothing")


func _look() -> void:
	for s in [["forge1", _sq(28, 38), "v077-entry.png"], ["forge1", _sq(17, 12), "v077-furnace.png"], ["forge2", _sq(20, 12), "v077-foundry.png"], ["forge2", _sq(34, 16), "v077-river.png"]]:
		await t.from_save("late", s[0], s[1])
		Run.banner.t = 0.0
		Forge.w.next = .1
		await t.step(150)
		await t.shot(s[2])

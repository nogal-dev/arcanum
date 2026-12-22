extends RefCounted
## Creatures in the Godot version, seen in the real game: the quarry's packs and guardian, creatures noticing you
## and calling their pack, their telegraphed magic, walking around rocks, the boss bar, killing one for experience,
## falling and waking in Hollowmere. (Numbers are compared with the browser by tools/godot/parity.mjs foe-.)

var t


func run(runner) -> void:
	t = runner
	await t.new_game("quarry")
	var world: GameWorld = t.main.world
	var P: Player = world.player
	var z: Dictionary = WorldData.ZONES.quarry
	var packs := 0
	# (one of its packs is an outlaw camp, with its own numbers)
	var camp := Bandits.camp_pack("quarry")
	for i in z.spawns.size(): packs += int(z.spawns[i].n) if i != camp else BanditData.CAMPS.quarry.kinds.size()
	# (a trouble's stand-in, like the rockslide's, is not a creature)
	var living: int = Run.E.filter(func(e): return not e.trouble).size()
	t.check(living == packs + 1, "the quarry has its packs and its guardian: %d creatures (%d + 1)" % [living, packs])
	var boss: Enemy = Run.E.filter(func(e): return e.tier == "boss")[0]
	t.check(boss.def.id == "colossus" and boss.lvl == Rules.zone_levels("quarry")[1] + 1, "the guardian is the %s at level %d" % [boss.def.id, boss.lvl])
	var elites := Run.E.filter(func(e): return e.tier == "elite").size()
	t.check(elites > 0, "some packs are led by an elite: %d" % elites)

	# walk up to the nearest pack: they notice you, call each other, and come to fight
	var sp0: Dictionary = z.spawns[0]
	var near := Run.E.filter(func(e): return Vector2(e.hx - sp0.x, e.hy - sp0.y).length() < 120)
	t.teleport(Vector2(sp0.x, sp0.y) + Vector2(300, 0))
	var hp0 := P.hp
	await t.step(40)
	t.check(near.all(func(e): return e.aggro), "the whole pack noticed you (%d creatures)" % near.size())
	await t.step(80)
	await t.shot("v051-pack.png")
	await t.step(160)
	var atks: int = near.reduce(func(a, e): return a + e.atk_idx, 0)
	t.check(atks >= near.size(), "they attack: %d attacks (health %.0f of %.0f; trees in between take some)" % [atks, P.hp, hp0])
	var close := near.filter(func(e): return e.position.distance_to(P.position) < 300).size()
	t.check(close == near.size(), "they came within range: %d of %d" % [close, near.size()])

	# kill one: experience and a kill
	var kills: int = Save.d.kills
	var cxp: int = Save.d.cxp
	var lvl0: int = Save.d.lvl
	near[0].hp = 0
	await t.step(2)
	t.check(Save.d.kills == kills + 1, "a kill counted")
	t.check(Save.d.cxp > cxp or Save.d.lvl > lvl0, "and it gave experience (%d → %d)" % [cxp, Save.d.cxp])
	t.check(not Run.E.has(near[0]), "it's gone from the world")

	# the guardian: its bar, with how much it resists each control
	P.hp = P.max
	for e in near: e.hp = 0
	await t.step(2)
	t.teleport(boss.position + Vector2(260, 0))
	await t.step(90)
	t.check(boss.aggro, "the guardian noticed you")
	Combat.stun_e(boss, 1.0)
	Combat.root_e(boss, 1.0)
	await t.step(30)
	await t.shot("v051-boss.png")

	# falling: the death screen, then you wake up in Hollowmere with nothing lost
	P.hp = 1
	Combat.hit_player(999, "earth", "nova", {"x": P.x + 50, "y": P.y})
	var xp_before: Dictionary = Save.d.xp.duplicate()  # (being hit teaches too)
	await t.step(2)
	t.check(Run.mode == "dead", "you fall")
	await t.shot("v051-dead.png")
	await t.step(160)
	t.check(Run.mode == "play" and world.zone.id == "hub", "and wake up in Hollowmere")
	t.check(P.hp == P.max, "with full health")
	t.check(Save.d.xp.hash() == xp_before.hash(), "nothing learned was lost")
	t.check(Run.E.is_empty(), "the village has no creatures")

	# back in the quarry the guardian is still there (it wasn't beaten); beaten, it stays down until the game is loaded
	world.enter_zone("quarry", Vector2(z.spawn[0], z.spawn[1]))
	await t.step(2)
	var b2: Array = Run.E.filter(func(e): return e.tier == "boss")
	t.check(b2.size() == 1, "the guardian is back")
	b2[0].hp = 0
	await t.step(2)
	world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(2)
	world.enter_zone("quarry", Vector2(z.spawn[0], z.spawn[1]))
	await t.step(2)
	t.check(Run.E.filter(func(e): return e.tier == "boss").is_empty(), "beaten, it stays down for this session")

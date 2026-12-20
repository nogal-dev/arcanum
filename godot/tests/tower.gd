extends RefCounted
## v0.66: the Sunward Tower. The way north from Stormcrag to the Sunward Rise, the tower standing on it (solid, with its
## door), its four floors as zones joined by stairs, the doorkeeper who takes in a mage whose karma is bright, the stairs
## that only the Order climbs (and only as far as its rank), and Old Maren who tells you where the tower is.
## Run one part alone: node tools/godot/test.mjs tower <part>

const PARTS := ["road", "door", "join", "climb", "maren"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			Run.fixed_random = -1
			await call("_" + part)
	main.world.test_input = {}


## Walk in a direction until the zone changes (or n frames pass); returns the zone you end in.
func _walk(dir: Vector2, n := 240) -> String:
	var from: String = Save.d.zone
	main.world.test_input = {"move": dir}
	var i := 0
	while Save.d.zone == from and i < n:
		await t.step(2)
		i += 2
	main.world.test_input = {}
	await t.step(2)
	return Save.d.zone


func _ex(zone: String, to: String) -> Dictionary:
	return WorldData.ZONES[zone].exits.filter(func(e): return e.to == to)[0]


func _road() -> void:
	# Stormcrag's old north branch now climbs a gorge to the edge
	var ex := _ex("crag", "rise")
	await t.from_save("bandits", "crag", Vector2(ex.x + ex.w / 2, 150))
	t.check(await _walk(Vector2.UP) == "rise", "Stormcrag's north road leads to the Sunward Rise")
	t.check(Run.P.position.y > 2200, "arriving at the Rise's south edge")
	var tower: Node = main.world.zone.get_node_or_null("Tower")
	t.check(tower != null, "the tower stands on its site")
	var site: Array = main.world.zone.map.layout.sites.tower
	t.check(main.world.zone.blocks_magic(Vector2(site[0], site[1] - 40), 4), "the tower is solid, to walking and to magic")
	t.check(not main.world.zone.bad_step(Vector2(site[0], site[1] + 160), 8), "its yard is open ground")
	t.check(Run.E.size() >= 10, "creatures roam the Rise (%d)" % Run.E.size())
	Run.P.position = Vector2(site[0], site[1] + 260)
	for e in Run.E: e.position += Vector2(4000, 0)
	await t.step(20)
	await t.shot("v066-rise.png")


func _door() -> void:
	var door := _ex("rise", "tower0")
	await t.from_save("bandits", "rise", Vector2(door.x + door.w / 2, door.y + 90))
	t.check(await _walk(Vector2.UP) == "tower0", "walking into the door takes you into the tower's hall")
	t.check(main.world.zone.def.get("safe", false), "the tower is safe")
	t.check(main.world.zone.has_node("Ground"), "dark around its walls")
	t.check(main.world.zone.bad_step(Vector2(200, 480), 2) or main.world.zone.bad_step(Vector2(3 * 48, 480), 2), "its round walls are solid")
	await t.step(30)
	await t.shot("v066-hall.png")
	t.check(await _walk(Vector2.DOWN) == "rise", "and out by the same door")
	t.check(Run.P.position.y > door.y + door.h, "standing in the yard again")


func _join() -> void:
	var none := func(): pass
	# karma 0: welcome in the hall, no further
	await t.from_save("bandits", "tower0", Vector2(480, 700))
	t.check(Quests.talk("porter", none, none).text == tr(GuildData.PORTER_OPEN), "the doorkeeper welcomes you to the hall")
	Run.P.position = Vector2(730, 504)
	t.check(await _walk(Vector2.RIGHT, 120) == "tower0", "but the stairs are not for you")
	# dark karma: cold
	Save.d.karma = -30.0
	t.check(Quests.talk("porter", none, none).text == tr(GuildData.PORTER_COLD), "a shadowed mage gets a cold word")
	# bright karma: asked to join
	Save.d.karma = 25.0
	var d := Quests.talk("porter", none, none)
	t.check(d.text == tr(GuildData.PORTER_ASK) and d.options.size() == 2, "a bright mage is asked to join")
	t.check(d.get("portrait", "") == "porter", "the doorkeeper has his own portrait")
	d.options[0].fn.call()
	t.check(Guild.member() and Guild.rank() == 0, "joined as an Apprentice")
	t.check(Quests.talk("porter", none, none).text == tr(GuildData.PORTER_BACK).format({"rank": tr("Apprentice")}), "and welcomed back as one")


func _climb() -> void:
	await t.from_save("bandits", "tower0", Vector2(730, 504), {"karma": 25.0, "guild": {"id": "sun", "rank": 0}})
	t.check(await _walk(Vector2.RIGHT) == "tower1", "an Apprentice climbs to the study")
	t.check(main.world.zone.def.npcs.size() == 4, "the archivist, the master and two apprentices are there")
	Run.P.position = Vector2(480, 600)
	await t.step(30)
	await t.shot("v066-study.png")
	Run.P.position = Vector2(230, 504)
	t.check(await _walk(Vector2.LEFT, 120) == "tower1", "the workshop is above an Apprentice's rank")
	Save.d.guild.rank = 2
	t.check(await _walk(Vector2.LEFT) == "tower2", "a Master goes on to the workshop")
	Run.P.position = Vector2(730, 504)
	t.check(await _walk(Vector2.RIGHT) == "tower3", "and up to the observatory")
	Run.P.position = Vector2(480, 520)
	await t.step(30)
	await t.shot("v066-observatory.png")
	var gm := Quests.talk("grandmaster", func(): pass, func(): pass)
	t.check(gm.text == tr(GuildData.GM_FIRST), "the Grand Master greets a new Master")
	gm = Quests.talk("grandmaster", func(): pass, func(): pass)
	t.check(gm.text == tr(GuildData.LINES.grandmaster), "and then speaks as usual")
	Run.P.position = Vector2(730, 504)
	t.check(await _walk(Vector2.RIGHT) == "tower2", "the stairs go back down")


func _maren() -> void:
	var none := func(): pass
	await t.from_save("bandits", "hub", Vector2.ZERO, {"karma": 5.0})
	t.check(Quests.talk("maren", none, none).text != tr(GuildData.MAREN_HINT), "Maren says nothing of the tower to a mage who isn't bright")
	Save.d.karma = 25.0
	var d := Quests.talk("maren", none, none)
	t.check(d.text == tr(GuildData.MAREN_HINT), "to a bright one she tells where the tower is")
	d.options[0].fn.call()
	t.check(Quests.talk("maren", none, none).text != tr(GuildData.MAREN_HINT), "once")

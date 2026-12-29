extends RefCounted
## v0.67: the Circle of Ash, the dark guild. The hidden way south of Saltmarsh (shown by the Contact's letter or a spared
## cultist), Gallows Crag, the catacombs and who may go down, joining and leaving (one guild at a time), and the
## Warlock's contracts.
## Run one part alone: node tools/godot/test.mjs circle <part>

const PARTS := ["way", "contact", "cultist", "join", "one", "work", "ashes", "debt", "look"]
const CAMP := Vector2(1411, 3331)
const DARK := {"karma": -25.0}
const MEMBER := {"karma": -25.0, "guild": {"id": "ash", "rank": 0}}
var t
var main
var none := func(): pass


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			Run.fixed_random = -1
			Run.dialog_next = {}
			Run.talk_now = {}
			await call("_" + part)
	main.world.test_input = {}


func _gallows_exit() -> Dictionary: return WorldData.ZONES.marsh.exits.filter(func(ex): return ex.to == "gallows")[0]


func _way() -> void:
	var ex := _gallows_exit()
	var at := Vector2(ex.x + ex.w / 2.0, ex.y - 140)
	await t.from_save("bandits", "marsh", at, {})
	t.check(not Guild.exit_open(ex), "the way south of Saltmarsh is hidden at first")
	t.check(main.world.zone.has_node("Reeds"), "behind the reeds")
	await t.shot("v067-reeds-closed.png")
	main.world.test_input = {"move": Vector2(0, 1)}
	await t.step(60)
	t.check(Run.zone.def.id == "marsh", "and walking there leads nowhere")
	Guild.know_way()
	t.check(Guild.exit_open(ex), "once known, it opens")
	await t.step(40)
	await t.shot("v067-reeds-open.png")
	main.world.player.position = at
	await t.step(60)
	main.world.test_input = {}
	t.check(Run.zone.def.id == "gallows", "and leads to Gallows Crag")
	await t.step(30)
	await t.shot("v067-gallows.png")
	t.check(main.world.zone.has_node("Keep"), "the ruined keep stands on the crag")
	var down: Dictionary = WorldData.ZONES.gallows.exits.filter(func(e): return e.to == "ash0")[0]
	main.world.player.position = Vector2(down.x + down.w + 50, down.y + down.h / 2.0)
	t.check(not main.world.zone.bad_step(main.world.player.position, 10), "the way down is reachable in the keep")
	await t.step(20)
	await t.shot("v067-keep.png")
	main.world.test_input = {"move": Vector2(-1, 0)}
	await t.step(60)
	main.world.test_input = {}
	t.check(Run.zone.def.id == "ash0", "and leads down into the catacombs")


func _contact() -> void:
	await t.from_save("bandits", "marsh", Vector2(2400, 1000), {"karma": 5.0})
	main.world.enter_zone("quarry", Vector2(5664, 7860))
	await t.step(5)
	t.check(Run.talk_now.is_empty(), "with ordinary karma, nobody comes")
	Save.d.karma = -25.0
	main.world.enter_zone("marsh", Vector2(2208, 130))
	await t.step(5)
	t.check(Run.talk_now.get("npc", "") == AshData.PORTER, "with dark karma, the Contact comes up to you out in the world")
	await t.step(200)
	t.check(main.dialog.visible, "and speaks to you")
	await t.shot("v067-contact.png")
	var d := Quests.talk(AshData.PORTER, none, none)
	t.check(d.text == tr(AshData.LETTER), "with a letter")
	d.options[0].fn.call()
	main.dialog.hide()
	Run.mode = "play"
	t.check(Guild.way_known(), "that shows you the hidden way")
	main.world.enter_zone("quarry", Vector2(5664, 7860))
	await t.step(5)
	t.check(Run.talk_now.is_empty(), "only once")


func _cultist() -> void:
	await t.from_save("bandits", "marsh", Vector2(2400, 1000), {})
	var c := Enemy.make("cultist", Vector2(2500, 1000), 3, "normal")
	main.world.add_creature(c)
	c.yielded = "asking"
	Bandits.choose(c, BanditData.SPARE)
	t.check(Guild.way_known(), "a cultist you spare tells you of the way")


func _join() -> void:
	await t.from_save("bandits", "ash0", Vector2(456, 300), {"karma": 30.0, "ways": {"gallows": 0.0}})
	t.check(Quests.talk("contact", none, none).text == tr(AshData.PORTER_COLD), "the Contact is cold with a bright mage")
	Save.d.karma = 0.0
	Save.d.ways = {"gallows": 0.0}
	t.check(Quests.talk("contact", none, none).text == tr(AshData.PORTER_OPEN), "and turns away the merely curious")
	t.check(Guild.stairs_shut(1, "ash") == tr(AshData.STAIRS_SHUT), "the stairs down are shut to outsiders")
	Save.d.karma = -25.0
	var d := Quests.talk("contact", none, none)
	t.check(d.text == tr(AshData.PORTER_ASK), "with dark karma, the Circle asks you in")
	d.options[0].fn.call()
	t.check(Guild.member("ash") and Guild.rank() == 0 and Guild.rank_name() == tr("Initiate"), "joined as an Initiate")
	t.check(Guild.stairs_shut(1, "ash") == "" and Guild.stairs_shut(2, "ash") != "", "the hall of rites opens, the sanctum not yet")
	main.world.enter_zone("ash1", Vector2(432, 560))
	await t.step(20)
	await t.shot("v067-rites.png")


func _one() -> void:
	await t.from_save("bandits", "tower0", Vector2(480, 600), MEMBER.merged({"ways": {"gallows": 0.0}}, true))
	var d := Quests.talk("porter", none, none)
	t.check(d.text == tr(GuildData.OTHER), "the Order won't take a member of the Circle")
	main.world.enter_zone("ash0", Vector2(456, 300))
	d = Quests.talk("contact", none, none)
	t.check(d.text == tr(AshData.PORTER_BACK).format({"rank": tr("Initiate")}) and d.options[0].label == tr(AshData.LEAVE), "your own doorkeeper lets you leave")
	d.options[0].fn.call()
	d = Quests.talk("contact", none, none)
	t.check(d.text == tr(AshData.LEAVE_ASK), "after asking once more")
	d.options[0].fn.call()
	t.check(not Guild.member(), "and you are in no guild")
	Save.d.karma = 25.0
	main.world.enter_zone("tower0", Vector2(480, 600))
	t.check(Quests.talk("porter", none, none).text == tr(GuildData.PORTER_ASK), "then the Order may take you")


func _work() -> void:
	await t.from_save("bandits", "ash1", Vector2(432, 560), MEMBER)
	var d := Quests.talk("warlock", none, none)
	t.check(d.text == tr(AshData.WORK) and d.options.size() == 4, "the Warlock has three contracts")
	t.check(Quests.talk("master", none, none).text == tr(GuildData.NOT_MEMBER), "Edric has none for the Circle")
	d.options[0].fn.call()
	Quests.talk("warlock", none, none).options[0].fn.call()
	t.check(Guild.contract_on("a_ashes"), "Ashes taken")
	Guild.on_trouble_razed()
	t.check(Guild.contract_state("a_ashes") == "ready", "a trouble razed on purpose does it")
	var k := Karma.value()
	Quests.talk("warlock", none, none).options[0].fn.call()
	t.check(Guild.contracts_done("ash") == 1 and Karma.value() < k, "rewarded, a little darker")
	Save.d.quests.a_fear = {"state": "active", "n": 0}
	Save.d.fame = {}
	Guild.fear_check()
	var feared := WorldData.ZONES.keys().any(func(z): return Karma.stage(z)[1] in AshData.FEAR)
	t.check(Guild.contract_on("a_fear") != feared, "a name to fear: done only where a place fears you")


## What you razed before he asked counts too.
func _ashes() -> void:
	await t.from_save("bandits", "ash1", Vector2(432, 560), MEMBER.merged({"razed": 1}, true))
	Quests.talk("warlock", none, none).options[0].fn.call()
	Quests.talk("warlock", none, none).options[0].fn.call()
	t.check(Guild.contract_state("a_ashes") == "ready", "done as soon as you take it")
	t.check(Quests.talk("warlock", none, none).text == tr(AshData.WORK_DONE), "and he pays")


func _debt() -> void:
	await t.from_save("bandits", "quarry", CAMP + Vector2(-260, 0), MEMBER.merged({"quests": {"a_debt": {"state": "active", "n": 0}}}, true))
	var camp := Run.E.filter(func(e): return e.camp != "")
	for e in camp: e.hp = 0
	await t.step(3)
	t.check(Guild.contract_state("a_debt") == "ready", "the quarry camp broken, its chief finished: the debt is paid")
	await t.from_save("bandits", "quarry", CAMP + Vector2(-260, 0), MEMBER.merged({"quests": {"a_debt": {"state": "active", "n": 0}}}, true))
	var chief: Enemy = Run.E.filter(func(e): return e.camp == "quarry" and e.def.id == "chief")[0]
	chief.yielded = "tied"
	Guild.on_bound(chief)
	Combat.enemy_died(chief)
	for e in Run.E.filter(func(e): return e.camp == "quarry" and e != chief): e.hp = 0
	await t.step(3)
	t.check(Bandits.broken("quarry") and Guild.contract_on("a_debt"), "tied up instead: it doesn't count")


func _look() -> void:
	await t.from_save("bandits", "ash0", Vector2(456, 300), MEMBER.merged({"ways": {"gallows": 0.0}}, true))
	await t.step(20)
	await t.shot("v067-ossuary.png")
	main.book.open_section("self", "mirror")
	await t.step(20)
	t.check(Guild.cloak() == "-ash1", "an Initiate wears the Circle's ragged black cloak")
	await t.shot("v067-mirror.png")
	t._close_book()

extends RefCounted
## v0.66.1: inside the Sunward Order. Master Edric's contracts (the lost page in the Drowned Archive, the great beast's
## pack on the Rise, a camp's chief brought in alive), rising in rank by contracts and karma, and the cloak the Order
## keeps while your karma has fallen.
## Run one part alone: node tools/godot/test.mjs contracts <part>

const PARTS := ["work", "page", "pack", "rope", "rank", "cloak", "look"]
const CAMP := Vector2(1411, 3331)
const MEMBER := {"karma": 25.0, "guild": {"id": "sun", "rank": 0}}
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
			await call("_" + part)
	main.world.test_input = {}


func _with(extra: Dictionary) -> Dictionary:
	var e := MEMBER.duplicate(true)
	e.merge(extra, true)
	return e


func _work() -> void:
	await t.from_save("bandits", "tower1", Vector2(480, 640), {"karma": 25.0})
	t.check(Quests.talk("master", none, none).text == tr(GuildData.NOT_MEMBER), "Edric has no work for someone outside the Order")
	Save.d.guild = {"id": "sun", "rank": 0}
	var d := Quests.talk("master", none, none)
	t.check(d.text == tr(GuildData.WORK) and d.options.size() == 4, "for a member: three contracts to choose from")
	d.options[2].fn.call()
	d = Quests.talk("master", none, none)
	t.check(d.text == tr(Quests.def("c_page").desc), "choosing one tells what it asks")
	d.options[0].fn.call()
	t.check(Guild.contract_on("c_page") and Save.d.pinned.has("c_page"), "accepted, and followed on screen")
	t.check(Quests.talk("master", none, none).text == tr(Quests.def("c_page").desc), "while on it, Edric reminds you of it")
	t.check(Quests.talk("tobin", none, none).text.find(tr("The outlaw chief")) < 0, "Tobin doesn't hand out the Order's contracts")
	main.world.enter_zone("tower1", Vector2(480, 640))
	main.book.open_section("journal", "quests")
	await t.step(20)
	await t.shot("v0661-journal.png")
	t._close_book()


func _page() -> void:
	var at := Vector2(GuildData.PAGE_AT[0], GuildData.PAGE_AT[1])
	await t.from_save("bandits", "archive2", at + Vector2(0, 160), _with({"quests": {"c_page": {"state": "active", "n": 0}}}))
	var page: Node = main.world.zone.get_node_or_null("Page")
	t.check(page != null, "Thessaly's page lies on the archive's second floor")
	t.check(not main.world.zone.bad_step(at, 10), "where you can reach it")
	for e in Run.E: e.position += Vector2(0, 2000)
	await t.step(10)
	await t.shot("v0661-page.png")
	t.teleport(at + Vector2(0, 20))
	await t.step(20)
	t.check(Guild.contract_state("c_page") == "ready", "picked up by walking over it")
	main.world.enter_zone("tower1", Vector2(480, 640))
	await t.step(2)
	var k0 := Karma.value()
	var x0: int = Save.d.cxp + Save.d.lvl * 100000
	var d := Quests.talk("master", none, none)
	t.check(d.text == tr(GuildData.WORK_DONE), "Edric thanks you")
	d.options[0].fn.call()
	t.check(Guild.contract_state("c_page") == "done" and Karma.value() > k0 and Save.d.cxp + Save.d.lvl * 100000 > x0, "the reward: experience, and lighter karma")


func _pack() -> void:
	await t.from_save("bandits", "rise", Vector2.ZERO, _with({"quests": {"c_pack": {"state": "active", "n": 0}}}))
	var pack := Run.E.filter(func(e): return e.contract == "c_pack")
	t.check(pack.size() == GuildData.PACK.size() and pack[0].tier == "elite", "the great beast and its pack are on the Rise")
	for e in pack:
		e.hp = 0
		await t.step(2)
	t.check(Guild.contract_state("c_pack") == "ready", "the last of them down: done")
	main.world.enter_zone("rise", Run.P.position)
	await t.step(2)
	t.check(Run.E.filter(func(e): return e.contract != "").is_empty(), "once beaten, it doesn't come back")


func _camp_people() -> Array: return Run.E.filter(func(e): return e.camp == "quarry")


func _rope() -> void:
	await t.from_save("bandits", "quarry", CAMP + Vector2(-260, 0), _with({"quests": {"c_rope": {"state": "active", "n": 0}}}))
	var chief: Enemy = _camp_people().filter(func(e): return e.def.id == "chief")[0]
	chief.hp = chief.max * .5
	chief.yield_rolled = true  # even one who already chose to fight on
	Combat.deal(chief, chief.max, Color.WHITE, true)
	t.check(chief.hp > 0, "a blow that would kill the chief only beats them")
	await t.step(3)
	t.check(chief.yielded == "asking", "and the chief yields")
	Bandits.choose(chief, BanditData.BIND)
	for e in _camp_people():
		if e != chief and e.hp > 0: e.hp = 0
	await t.step(3)
	t.check(Guild.contract_state("c_rope") == "ready", "the camp broken with its chief tied up: done")
	# another try where one who yielded is finished
	await t.from_save("bandits", "quarry", CAMP + Vector2(-260, 0), _with({"quests": {"c_rope": {"state": "active", "n": 0}}}))
	var b: Enemy = _camp_people().filter(func(e): return e.def.id == "bandit")[0]
	b.hp = b.max * .2
	await t.step(3)
	if b.yielded != "asking":
		b.yielded = "asking"
	Bandits.choose(b, BanditData.FINISH)
	t.check(Save.d.quests.c_rope.get("failed", false), "finishing one who yields spoils it")
	chief = _camp_people().filter(func(e): return e.def.id == "chief")[0]
	chief.hp = 1
	chief.yielded = "asking"
	Bandits.choose(chief, BanditData.BIND)
	for e in _camp_people():
		if e != chief and e.hp > 0: e.hp = 0
	await t.step(3)
	t.check(Guild.contract_on("c_rope") and not Save.d.quests.c_rope.get("failed", false), "this camp won't count; the contract waits for another")


func _rank() -> void:
	var two := {"c_page": {"state": "done", "n": 0}, "c_pack": {"state": "ready", "n": 0}}
	await t.from_save("bandits", "tower1", Vector2(480, 640), _with({"karma": 32.0, "quests": two}))
	var d := Quests.talk("master", none, none)
	d.options[0].fn.call()
	t.check(Guild.rank() == 0, "two contracts but karma under +35 (+2 for the contract): still an Apprentice")
	Save.d.karma = 36.0
	d = Quests.talk("master", none, none)
	t.check(d.text == tr(GuildData.RANK_UP).format({"rank": tr("Brother or Sister")}) and Guild.rank() == 1, "two contracts and +35: Brother or Sister")
	t.check(Guild.stairs_shut(2) == "" and Guild.stairs_shut(3) != "", "the workshop opens, not the observatory")
	Save.d.quests.c_rope = {"state": "done", "n": 0}
	Save.d.karma = 59.0
	t.check(Quests.talk("master", none, none).text != tr(GuildData.RANK_MASTER), "three contracts but under +60: not yet a Master")
	Save.d.karma = 61.0
	t.check(Quests.talk("porter", none, none).text == tr(GuildData.RANK_MASTER) and Guild.rank() == 2, "three and +60: a Master (the doorkeeper tells you too)")
	t.check(Quests.talk("master", none, none).text == tr(GuildData.WORK_NONE), "no more work for now")


func _cloak() -> void:
	await t.from_save("bandits", "tower0", Vector2(730, 504), _with({"karma": 10.0}))
	t.check(Guild.stairs_shut(1) == tr(GuildData.CLOAK_TAKEN), "karma fallen under +20: the stairs are shut")
	t.check(Quests.talk("porter", none, none).text == tr(GuildData.CLOAK_TAKEN) and Save.d.guild.cloak_off, "and the doorkeeper keeps your cloak")
	t.check(Guild.member() and Guild.rank() == 0, "you keep your rank")
	Save.d.karma = 22.0
	var d := Quests.talk("porter", none, none)
	t.check(not Save.d.guild.cloak_off and d.text == tr(GuildData.PORTER_BACK).format({"rank": tr("Apprentice")}), "back over +20: the cloak is yours again")


func _look() -> void:
	await t.from_save("bandits", "tower0", Vector2(480, 600), _with({}))
	t.check(Run.P.sprite_name().ends_with("-order1"), "an Apprentice wears the Order's plain white cloak")
	var shots := []
	for r in 3:
		Save.d.guild.rank = r
		Save.d.karma = 70.0
		Run.P.refresh_look()
		t.check(ResourceLoader.exists("res://assets/people/%s.png" % Run.P.sprite_name()) and ResourceLoader.exists("res://assets/people/portraits/%s.png" % Run.P.sprite_name()), "rank %d: its cloak, from above and in the portrait" % (r + 1))
	Save.d.guild.wear = false
	Run.P.refresh_look()
	t.check(not Run.P.sprite_name().contains("order"), "left off when you choose")
	Save.d.guild.wear = true
	Save.d.karma = 5.0
	Run.P.refresh_look()
	t.check(not Run.P.sprite_name().contains("order"), "and kept by the Order while your karma has fallen")
	Save.d.karma = 70.0
	Save.d.guild.rank = 2
	Run.P.refresh_look()
	main.book.open_section("self", "mirror")
	await t.step(25)
	await t.shot("v0661-mirror.png")
	t._close_book()

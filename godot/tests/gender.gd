extends RefCounted
## v0.67.1: your mage is a man or a woman. The words people use for you follow it, in both languages: ranks, greetings,
## race names, the karma and fame you carry, and the lines that call you mage. The name you roll follows it too.

var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var lang := TranslationServer.get_locale()
	await t.from_save("bandits", "tower0", Vector2(480, 600), {"karma": 40.0, "guild": {"id": "sun", "rank": 1}})
	TranslationServer.set_locale("es")
	# her own pictures (v0.110.1): every race, robe, cloak and pose there is of him, there is of her
	var gone := []
	for f0 in DirAccess.get_files_at("res://assets/people"):
		if f0.ends_with(".png.import") and f0.begins_with("mage-") and not f0.begins_with("mage-f-") and not ResourceLoader.exists("res://assets/people/" + f0.trim_suffix(".import").replace("mage-", "mage-f-")): gone.append(f0)
	for f0 in DirAccess.get_files_at("res://assets/people/portraits"):
		if f0.ends_with(".png.import") and f0.begins_with("mage-") and not f0.begins_with("mage-f-") and not ResourceLoader.exists("res://assets/people/portraits/" + f0.trim_suffix(".import").replace("mage-", "mage-f-")): gone.append("portraits/" + f0)
	t.check(gone.is_empty(), "a woman has every picture a man has %s" % [gone.slice(0, 4)])
	Save.d.gender = "f"
	Save.d.race = "elf"
	Run.P.refresh_look()
	t.check(Player.sprite_name() == "mage-f-elf-%s-order2" % Save.d.robe and Run.P._sprite.texture.resource_path.get_file().begins_with("mage-f-elf"), "in the world she is a woman: %s" % Player.sprite_name())
	await t.step(20)
	await t.shot("v1101-world.png")
	Save.d.race = "human"
	Save.d.gender = "m"
	t.check(Guild.rank_name() == "Hermano" and tr("Human") == "Humano", "a man: Hermano, Humano")
	Save.d.gender = "f"
	t.check(Guild.rank_name() == "Hermana" and tr("Human") == "Humana", "a woman: Hermana, Humana")
	t.check(tr("You are welcome") == "Eres bienvenida" and tr("Famous") == "Famosa", "welcome and famous for her")
	var keys := []
	var f := FileAccess.open("res://i18n/strings.csv", FileAccess.READ)
	f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() > 2 and row[2].contains("|"): keys.append(row[0])
	var maga := keys.filter(func(k): return tr(k).contains("maga")).size()
	var marks := []
	for g in ["m", "f"]:
		Save.d.gender = g
		for k in keys:
			if Gendered._re.search(tr(k)) != null: marks.append(k)
	Save.d.gender = "f"
	t.check(maga >= 30, "dozens of lines call her maga (%d)" % maga)
	t.check(marks.is_empty(), "no marks are ever left in what is shown %s" % [marks.slice(0, 3)])
	TranslationServer.set_locale("en")
	t.check(Guild.rank_name() == "Sister", "in English, Sister")
	Save.d.gender = "m"
	t.check(Guild.rank_name() == "Brother", "and Brother")
	Save.d.gender = "f"
	var names := []
	for i in 12: names.append(Names.mine("human"))
	t.check(names.all(func(n): return not (n.split(" ")[0] in ["William", "John", "Robert", "Richard", "Thomas", "Henry", "Hugh", "Walter"])), "a woman's rolled name is a woman's")
	TranslationServer.set_locale("es")
	main.book.open_section("self", "profile")
	await t.step(20)
	await t.shot("v0671-profile.png")
	t._close_book()
	Save.d.gender = "f"
	Save.d.name = Names.mine("elf")
	Save.d.race = "elf"
	main.menus.show()
	main.menus.show_view("start")
	await t.step(15)
	await t.shot("v0671-new.png")
	main.menus.hide()
	TranslationServer.set_locale(lang)

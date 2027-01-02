class_name DebugPanel
extends PanelContainer
## The test panel (F1, or Select on a controller): set up magic without playing up to it, to try every element and
## form in the Godot version. Spells in the four slots (with an infusion), every mastery at one level, every
## milestone on its first or second option, creatures to practise on, and mana that never runs out.
## It changes the loaded save, so use a slot you don't mind. The game waits while it is open.

signal closed

var world: GameWorld
var _slot_el: Array[OptionButton] = []
var _slot_form: Array[OptionButton] = []
var _slot_inf: Array[OptionButton] = []
var _level: SpinBox
var _picks: OptionButton
var _free_mana: CheckBox
var _assist: CheckBox
var _fight: CheckBox
var _first: Control
## Free mana only once the panel has been used, never in an ordinary game.
var _used := false


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_CENTER)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var title := Label.new()
	title.text = tr("Test panel")
	title.add_theme_font_override("font", Look.TITLE)
	title.add_theme_font_size_override("font_size", 22)
	box.add_child(title)

	# the four spell slots
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	box.add_child(grid)
	for h in ["", tr("Element"), tr("Form"), tr("Infused with")]: grid.add_child(_label(h))
	for i in 4:
		grid.add_child(_label(Controls.prompt("cast_%d" % (i + 1))))
		var el := _options([""] + MagicData.ELS + MagicData.LATE, func(id): return tr(MagicData.ELEMENTS[id].name) if id != "" else "—")
		var form := _options([""] + MagicData.FORM_IDS, func(id): return tr(MagicData.FORMS[id].name) if id != "" else "—")
		var inf := _options([""] + MagicData.ELS, func(id): return tr(MagicData.ELEMENTS[id].name) if id != "" else "—")
		grid.add_child(el)
		grid.add_child(form)
		grid.add_child(inf)
		_slot_el.append(el)
		_slot_form.append(form)
		_slot_inf.append(inf)
		if i == 0: _first = el

	# mastery and milestones
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	row.add_child(_label(tr("Every mastery at level")))
	_level = SpinBox.new()
	_level.min_value = 0
	_level.max_value = 30
	_level.value = 10
	row.add_child(_level)
	row.add_child(_label(tr("Milestones")))
	_picks = _options(["none", "first", "second"], func(id): return {"none": tr("none chosen"), "first": tr("every first option"), "second": tr("every second option")}[id])
	row.add_child(_picks)
	row.add_child(_button(tr("Save as test start"), _save_test_start))

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 12)
	box.add_child(row2)
	_free_mana = CheckBox.new()
	_free_mana.text = tr("Mana never runs out")
	_free_mana.button_pressed = true
	row2.add_child(_free_mana)
	_fight = CheckBox.new()
	_fight.text = tr("Creatures fight back")
	_fight.button_pressed = true
	row2.add_child(_fight)
	_assist = CheckBox.new()
	_assist.text = tr("Aim assist on the stick")
	_assist.button_pressed = Save.settings.get("aimAssist", true)
	_assist.toggled.connect(func(on: bool):
		Save.settings.aimAssist = on
		Save.save_settings())
	row2.add_child(_assist)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	buttons.add_child(_button(tr("Apply"), _apply))
	buttons.add_child(_button(tr("Creatures"), func(): _spawn("normal")))
	buttons.add_child(_button(tr("Elite"), func(): _spawn("elite")))
	buttons.add_child(_button(tr("Boss"), func(): _spawn("boss")))
	buttons.add_child(_button(tr("Clear"), _clear))
	buttons.add_child(_button(tr("Where blows land"), func(): Hits.show = not Hits.show))
	buttons.add_child(_button(tr("Close"), close))
	# one that throws you orbs of the element you choose (v0.223), to meet them in the air with yours
	var orow0 := HBoxContainer.new()
	orow0.add_theme_constant_override("separation", 8)
	box.add_child(orow0)
	orow0.add_child(_label(tr("A target that throws orbs of")))
	var thrown := _options(MagicData.ELS + MagicData.LATE, func(id): return tr(MagicData.ELEMENTS[id].name))
	orow0.add_child(thrown)
	orow0.add_child(_button(tr("Set it there"), func(): _thrower(thrown.get_selected_metadata())))

	# karma, to try both paths: shift it, or leave word of a deed here
	var krow := HBoxContainer.new()
	krow.add_theme_constant_override("separation", 8)
	box.add_child(krow)
	krow.add_child(_label(tr("Karma")))
	krow.add_child(_button(tr("Light +20"), func(): _karma(20)))
	krow.add_child(_button(tr("Dark −20"), func(): _karma(-20)))
	krow.add_child(_button(tr("Good word here"), func(): _word("good")))
	krow.add_child(_button(tr("Bad word here"), func(): _word("bad")))
	krow.add_child(_button(tr("Forget"), func():
		Save.d.karma = 0.0
		Save.d.word = []
		_karma(0)))
	# money (0.1)
	var purse_row := HBoxContainer.new()
	purse_row.add_theme_constant_override("separation", 8)
	box.add_child(purse_row)
	purse_row.add_child(_label(tr("Money")))
	purse_row.add_child(_button("+100", func(): Purse.gain(100)))
	purse_row.add_child(_button(tr("Three potions of each"), _potions))
	purse_row.add_child(_button(tr("Empty the purse"), func(): Save.d.erase("purse")))
	# the workshops' silence (v0.111), to hear it: from the top key, the last turn of the low one, the cellar or the yard
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	box.add_child(hrow)
	hrow.add_child(_label(tr("The workshops' silence")))
	hrow.add_child(_button(tr("From the first key"), func(): _hush("keys")))
	hrow.add_child(_button(tr("From the last turn"), func(): _hush("last")))
	hrow.add_child(_button(tr("The cellar"), func(): _hush("cellar")))
	hrow.add_child(_button(tr("The yard"), func(): _hush("yard")))
	# the quarry's missions (v0.117)
	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 8)
	box.add_child(qrow)
	qrow.add_child(_label(tr("Greystone Quarry")))
	qrow.add_child(_button(tr("The three mouths"), func(): _quarry("mouths")))
	qrow.add_child(_button(tr("The way down"), func(): _quarry("down")))
	qrow.add_child(_button(tr("The barrier at the pit"), func(): _quarry("held")))
	# the night of the open door (v0.118), from each of its ends too
	var orow := HBoxContainer.new()
	orow.add_theme_constant_override("separation", 8)
	box.add_child(orow)
	orow.add_child(_label(tr("The open door")))
	for q in [["The evening before", "dunstan"], ["The night", "night"], ["At Rook's back", "rook"], ["They have seen you", "charge"]]: orow.add_child(_button(tr(q[0]), func(): _door(q[1])))
	var erow := HBoxContainer.new()
	erow.add_theme_constant_override("separation", 8)
	box.add_child(erow)
	erow.add_child(_label(tr("How it ended")))
	for q in [["Nobody saw you", "unseen"], ["They saw you", "seen"], ["With his three nights", "deal"], ["Three days after the lie", "turned"]]: erow.add_child(_button(tr(q[0]), func(): _door(q[1])))
	# the Colossus and the quarry at work (v0.119)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 8)
	box.add_child(crow)
	crow.add_child(_label(tr("The heap of stones")))
	for q in [["That morning", "morning"], ["It is already up", "up"], ["On its knees", "kneel"], ["The last wedge", "last"], ["The morning, after the lie", "lie"], ["The quarry at work", "works"]]: crow.add_child(_button(tr(q[0]), func():
		close()
		Colossus.rehearse(world, q[1])))
	# Signe, by what you find and by what you told; and what the hill keeps (v0.120)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	box.add_child(srow)
	srow.add_child(_button(tr("Three and one: Thora asks"), func(): _signe("ask")))
	srow.add_child(_button(tr("The gallery"), func(): _signe("gallery")))
	srow.add_child(_button(tr("Her tag in your hand"), func(): _signe("tag")))
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 8)
	box.add_child(trow)
	trow.add_child(_label(tr("Days later")))
	for q in [["You told Thora", "thora"], ["The truth to Dunstan", "truth"], ["The lie to Dunstan", "lie"], ["Only the lamp", "lamp"], ["You found nothing", "none"]]: trow.add_child(_button(tr(q[0]), func(): _signe(q[1])))
	var hrow2 := HBoxContainer.new()
	hrow2.add_theme_constant_override("separation", 8)
	box.add_child(hrow2)
	hrow2.add_child(_label(tr("The hill's secrets")))
	for q in [["The stone", "stone"], ["Almost home", "ring"], ["The sheep", "clover"], ["The shepherd", "gerda"], ["The islet", "islet"], ["The split block", "block"]]: hrow2.add_child(_button(tr(q[0]), func():
		close()
		QuarrySecrets.rehearse(world, q[1])))
	# the capital's sill: three ways to get it, and what lies in the gate afterwards (v0.121)
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 8)
	box.add_child(lrow)
	for q in [["One single stone: at the gate", "ask"], ["Nine wedges", "cut"], ["Six stones", "stones"], ["One of the Quiet Ones", "quiet"]]: lrow.add_child(_button(tr(q[0]), func(): _sill(q[1])))
	var lrow2 := HBoxContainer.new()
	lrow2.add_theme_constant_override("separation", 8)
	box.add_child(lrow2)
	lrow2.add_child(_label(tr("In the west gate")))
	for q in [["Jory's", "cut_laid"], ["The old number", "found_laid"], ["The Quiet One", "quiet_laid"], ["The cracked one", "cracked"], ["Weeks later", "broke"]]: lrow2.add_child(_button(tr(q[0]), func(): _sill(q[1])))
	# the marsh (v0.122): the tide as you want it, and its places
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 8)
	box.add_child(mrow)
	mrow.add_child(_label(tr("The Saltmarsh")))
	for q in [["Low tide", "low"], ["High tide", "high"], ["The quay", "quay"], ["The hermitage", "monks"], ["The lighthouse", "light"], ["The sandbank", "bar"], ["The Archive's window", "window"], ["The cliff", "cliff"]]: mrow.add_child(_button(tr(q[0]), func(): _marsh(q[1])))
	var mrow2 := HBoxContainer.new()
	mrow2.add_theme_constant_override("separation", 8)
	box.add_child(mrow2)
	mrow2.add_child(_label(tr("The sinking road")))
	for q in [["Sanna's door", "door"], ["With the cart", "cart"], ["Three lights", "lights"], ["The yellow for last", "yellow"], ["The white for last", "pale"], ["The blue for last", "blue"]]: mrow2.add_child(_button(tr(q[0]), func(): _sinking(q[1])))
	var mrow3 := HBoxContainer.new()
	mrow3.add_theme_constant_override("separation", 8)
	box.add_child(mrow3)
	mrow3.add_child(_label(tr("Back in the village")))
	for q in [["The salt went out", "ship"], ["Without Perkin", "dead"], ["Without Marl", "men"], ["Without the salt", "sea"]]: mrow3.add_child(_button(tr(q[0]), func(): _sinking(q[1])))
	var mrow4 := HBoxContainer.new()
	mrow4.add_theme_constant_override("separation", 8)
	box.add_child(mrow4)
	mrow4.add_child(_label(tr("The night in the reeds")))
	for q in [["In the village, before", "door"], ["By the boat", "boat"], ["The barge comes", "barge"], ["They see you", "seen"], ["Fire in the reeds", "alight"], ["The lanterns", "eve"], ["Lowen's boat", "lowen"]]: mrow4.add_child(_button(tr(q[0]), func(): _reeds(q[1])))
	var mrow5 := HBoxContainer.new()
	mrow5.add_theme_constant_override("separation", 8)
	box.add_child(mrow5)
	mrow5.add_child(_label(tr("The reeds, after")))
	for q in [["They came back", "quiet"], ["The barge took them", "lost"], ["Everything burnt", "fire"]]: mrow5.add_child(_button(tr(q[0]), func(): _reeds(q[1])))
	var mrow6 := HBoxContainer.new()
	mrow6.add_theme_constant_override("separation", 8)
	box.add_child(mrow6)
	mrow6.add_child(_label(tr("The witch")))
	for q in [["Before, with Sanna", "door"], ["Her house", "house"], ["Under the causeway, with Wystan", "piles"], ["The ice, knowing nothing", "blind"], ["The ice, knowing", "knowing"], ["The ice, with Wystan", "wystan"]]: mrow6.add_child(_button(tr(q[0]), func(): _witch(q[1])))
	var mrow7 := HBoxContainer.new()
	mrow7.add_theme_constant_override("separation", 8)
	box.add_child(mrow7)
	mrow7.add_child(_label(tr("The witch, after")))
	for q in [["You killed her", "dead"], ["She trusts you", "truth"], ["You said she's dead", "lie"], ["Wystan told them", "wystan_told"]]: mrow7.add_child(_button(tr(q[0]), func(): _witch(q[1])))
	var mrow8 := HBoxContainer.new()
	mrow8.add_theme_constant_override("separation", 8)
	box.add_child(mrow8)
	mrow8.add_child(_label(tr("The lighthouse")))
	for q in [["With Abel, before", "door"], ["On the headland", "head"], ["They fight", "fight"], ["The offer, heard", "offer"], ["The trap", "trap"], ["At the quay, the trap", "quay_trap"], ["At the quay, handing him over", "quay_sell"]]: mrow8.add_child(_button(tr(q[0]), func(): _beacon(q[1])))
	var mrow9 := HBoxContainer.new()
	mrow9.add_theme_constant_override("separation", 8)
	box.add_child(mrow9)
	mrow9.add_child(_label(tr("The lighthouse, after")))
	for q in [["To light it", "light"], ["Lit", "lit"], ["Lit, with a death", "dead"], ["He was handed over", "sold"], ["They took him", "lost"]]: mrow9.add_child(_button(tr(q[0]), func(): _beacon(q[1])))
	var mrow10 := HBoxContainer.new()
	mrow10.add_theme_constant_override("separation", 8)
	box.add_child(mrow10)
	mrow10.add_child(_label(tr("The drowned bell")))
	for q in [["The monks, before", "monks"], ["In the church", "church"], ["Four casks on it", "tied"], ["Rowing it", "tow"], ["With Wystan alongside", "wystan"], ["It's the monks'", "hermitage"], ["It's the village's", "village"], ["The marsh dry", "dry"]]: mrow10.add_child(_button(tr(q[0]), func(): _knell(q[1])))
	var mrow11 := HBoxContainer.new()
	mrow11.add_theme_constant_override("separation", 8)
	box.add_child(mrow11)
	mrow11.add_child(_label(tr("The great tide")))
	for q in [["At the window", "window"], ["On the dyke", "dyke"], ["People in the water", "row"], ["The wave, with Wystan", "wystan"], ["The wave, and nobody goes", "nobody"], ["The wave, without her", "dead"], ["Talking to Sanna", "tell"], ["Halla in the Archive", "inside"], ["She comes out", "out"]]: mrow11.add_child(_button(tr(q[0]), func(): _surge(q[1])))
	var mrow12 := HBoxContainer.new()
	mrow12.add_theme_constant_override("separation", 8)
	box.add_child(mrow12)
	mrow12.add_child(_label(tr("What grows down there")))
	for q in [["Halla warns you", "halla"], ["At the blowhole", "blow"], ["By the mouth", "mouth"], ["In front of him", "him"], ["The tide inside", "flood"], ["At the hull", "hull"], ["Rowing the hull", "tow"], ["A house is missing", "gone"], ["With a house on", "house"]]: mrow12.add_child(_button(tr(q[0]), func(): _hermit(q[1])))
	# the creatures of the water (v0.166): where each lives
	var wrow := HBoxContainer.new()
	wrow.add_theme_constant_override("separation", 8)
	box.add_child(wrow)
	wrow.add_child(_label(tr("Water creatures")))
	for q in [["The scriptorium", "desk"], ["The stacks", "stacks"], ["The canal", "canal"], ["The great channel's eels", "eels"], ["The jellyfish", "jellies"], ["The sea cave", "cave"]]: wrow.add_child(_button(tr(q[0]), func(): _water(q[1])))
	# the hour of the day (v0.172)
	var dayrow := HBoxContainer.new()
	dayrow.add_theme_constant_override("separation", 8)
	box.add_child(dayrow)
	dayrow.add_child(_label(tr("The hour")))
	for q in DaytimeData.HOURS: dayrow.add_child(_button(tr(q[0]), func():
		close()
		Daytime.wait(float(q[1]))))
	dayrow.add_child(_button(tr("The Galecrag's night creatures"), func(): _guild("night")))
	dayrow.add_child(_button(tr("Rimewater's night creatures"), func(): _guild("rimenight")))
	# the bestiary (v0.218)
	var berow := HBoxContainer.new()
	berow.add_theme_constant_override("separation", 8)
	box.add_child(berow)
	berow.add_child(_label(tr("The bestiary")))
	for q in [["One victory left of each", "near"], ["All understood", "done"], ["With the last note", "worn"]]: berow.add_child(_button(tr(q[0]), func():
		close()
		Bestiary.rehearse(q[1])))
	# the adventurers' guild (v0.168)
	var adrow := HBoxContainer.new()
	adrow.add_theme_constant_override("separation", 8)
	box.add_child(adrow)
	adrow.add_child(_label(tr(AdventurerWords.RANK_LINE)))
	for q in AdventurerWords.F1: adrow.add_child(_button(tr(q[0]), func(): _guild(q[1])))
	var hirerow := HBoxContainer.new()
	hirerow.add_theme_constant_override("separation", 8)
	box.add_child(hirerow)
	hirerow.add_child(_label(tr("Hired")))
	for q in HiredWords.F1: hirerow.add_child(_button(tr(q[0]), func(): _hire(q[1])))
	var coachrow := HBoxContainer.new()
	coachrow.add_theme_constant_override("separation", 8)
	box.add_child(coachrow)
	coachrow.add_child(_label(tr("The coaches")))
	for z in CoachData.STOPS: coachrow.add_child(_button(tr(WorldData.ZONES[z].name), func(): _coach(z)))
	# Rimewater's secrets (v0.167)
	var rsrow := HBoxContainer.new()
	rsrow.add_theme_constant_override("separation", 8)
	box.add_child(rsrow)
	rsrow.add_child(_label(tr("Rimewater's secrets")))
	for q in [["Ilse hums", "hum"], ["The glass trees", "trees"], ["The big tree", "bark"], ["The prints", "trail"], ["The den", "den"], ["All found, to be told", "found"], ["The waterfall", "climb"], ["The giant's pick", "pick"], ["Halvard's savings", "hoard"], ["The letter to Halla", "halla"]]: rsrow.add_child(_button(tr(q[0]), func(): _rime(q[1])))
	# the Cinder Road (v0.132): its places
	var arow := HBoxContainer.new()
	arow.add_theme_constant_override("separation", 8)
	box.add_child(arow)
	arow.add_child(_label(tr("Cinder Road")))
	for q in [["Wenna's farm", "farm"], ["The camp", "camp"], ["The springs", "springs"], ["The buried village", "village"], ["The bridge", "bridge"], ["The lake of lava", "lake"], ["The Forge's door", "door"], ["The lava's gate", "gate"], ["The road north", "north"], ["The way to the sea", "sea"]]: arow.add_child(_button(tr(q[0]), func(): _ash(q[1])))
	var arow2 := HBoxContainer.new()
	arow2.add_theme_constant_override("separation", 8)
	box.add_child(arow2)
	arow2.add_child(_label(tr("The flow")))
	for q in [["You get to the farm", "farm"], ["The first hollow", "bend0"], ["The second", "bend1"], ["The third", "bend2"], ["A wall too far down", "over"], ["Too late", "late"], ["Three led aside", "held"], ["Two", "door"], ["One", "shed"], ["None", "hives"], ["The dry field", "field"], ["The stakes", "stakes"], ["Afterwards", "after"]]: arow2.add_child(_button(tr(q[0]), func(): _flow(q[1])))
	var arow3 := HBoxContainer.new()
	arow3.add_theme_constant_override("separation", 8)
	box.add_child(arow3)
	arow3.add_child(_label(tr("The goats on the rock")))
	for q in [["The camp", "camp"], ["The rock", "rock"], ["Only the old one", "old"], ["All of them", "all"], ["Some of them", "some"], ["Only Joss", "joss"]]: arow3.add_child(_button(tr(q[0]), func(): _herd(q[1])))
	var arow4 := HBoxContainer.new()
	arow4.add_theme_constant_override("separation", 8)
	box.add_child(arow4)
	arow4.add_child(_label(tr("The big one")))
	for q in [["The springs", "first"], ["With the quest", "asked"], ["Only one mouth left", "three"], ["The four stopped", "hot"], ["One that whistles", "whistle"]]: arow4.add_child(_button(tr(q[0]), func(): _spout(q[1])))
	var arow5 := HBoxContainer.new()
	arow5.add_theme_constant_override("separation", 8)
	box.add_child(arow5)
	arow5.add_child(_label(tr("The smoke")))
	for q in [["By the chimney", "first"], ["Behind the cupboard", "below"], ["The iron post", "post"], ["Under the ledge", "ledge"], ["With the letter", "letter"], ["He has come up", "out"]]: arow5.add_child(_button(tr(q[0]), func(): _smoke(q[1])))
	var drow := HBoxContainer.new()
	drow.add_theme_constant_override("separation", 8)
	box.add_child(drow)
	drow.add_child(_label(tr("A drop")))
	for q in [["Ilse calls", "first"], ["With the drawing", "paper"], ["The watch", "watch"], ["The fish", "fish"], ["In the bucket", "pail"], ["Two proofs", "two"], ["Three proofs", "three"], ["Some believe", "some"], ["All believe", "all"], ["You lied", "dead"]]: drow.add_child(_button(tr(q[0]), func(): _drop(q[1])))
	var misrw := HBoxContainer.new()
	misrw.add_theme_constant_override("separation", 8)
	box.add_child(misrw)
	misrw.add_child(_label(tr("One is missing")))
	for q in [["Twelve beds", "call"], ["The cut", "told"], ["Ragna", "found"], ["With Sunniva", "her"], ["The sled goes", "race"], ["The sled stopped", "stopped"], ["The block, alone", "push"], ["With her lads", "helped"], ["Ashore", "home"], ["Torvald awake", "alive"], ["Torvald dead", "dead"], ["Sold", "sold"], ["Too late", "late"]]: misrw.add_child(_button(tr(q[0]), func(): _missing(q[1])))
	var prrw := HBoxContainer.new()
	prrw.add_theme_constant_override("separation", 8)
	box.add_child(prrw)
	prrw.add_child(_label(tr("Props")))
	for q in [["The nail", "call", "alive"], ["The street", "street", "alive"], ["The lake", "lake", "alive"], ["The cut, with Ragna", "cut", "alive"], ["The cut, without her", "cut", "late"], ["The last one", "last", "alive"], ["It leans", "set", "alive"], ["Only two", "part", "dead"], ["On the ledge", "up", "alive"], ["All done", "done", "alive"]]: prrw.add_child(_button(tr(q[0]), func(): _props(q[1], q[2])))
	var thrw := HBoxContainer.new()
	thrw.add_theme_constant_override("separation", 8)
	box.add_child(thrw)
	thrw.add_child(_label(tr("The first one")))
	for q in [["They argue", "call"], ["Choose", "met"], ["Solveig", "go:solveig"], ["Yrsa", "go:yrsa"], ["The carter", "go:carter"], ["The block out", "out:solveig"], ["Yrsa awake", "alive:yrsa"], ["Hemming awake", "alive:carter"], ["Solveig dead", "dead:solveig"]]: thrw.add_child(_button(tr(q[0]), func(): _thaw(q[1])))
	var arow6 := HBoxContainer.new()
	arow6.add_theme_constant_override("separation", 8)
	box.add_child(arow6)
	arow6.add_child(_label(tr("The favour")))
	for q in [["Wenna asks", "wall"], ["Tansy asks", "pasture"], ["The string", "string"], ["The grey grass", "grass"], ["The night", "night"], ["Two rows, stone", "work"], ["Two rows, hay", "hay"]]: arow6.add_child(_button(tr(q[0]), func(): _favour(q[1])))
	var arow7 := HBoxContainer.new()
	arow7.add_theme_constant_override("separation", 8)
	box.add_child(arow7)
	for q in [["The straight wall", "up"], ["The black wall", "black"], ["The farm, afterwards", "after"], ["Aldous comes down", "gather"], ["He comes down too soon", "quarrel"]]: arow7.add_child(_button(tr(q[0]), func(): _favour(q[1])))
	var arow8 := HBoxContainer.new()
	arow8.add_theme_constant_override("separation", 8)
	box.add_child(arow8)
	arow8.add_child(_label(tr("The great night")))
	for q in [["Bryn asks", "bryn"], ["Aldous knows when", "ask"], ["It comes down", "house"], ["Everybody to the drain", "drain"], ["One table", "table"], ["The tents, lost", "camp"], ["The farm, lost", "farm"], ["Not a word", "gone"]]: arow8.add_child(_button(tr(q[0]), func(): _spill(q[1])))
	var arow9 := HBoxContainer.new()
	arow9.add_theme_constant_override("separation", 8)
	box.add_child(arow9)
	arow9.add_child(_label(tr("The door from inside")))
	for q in [["Aldous and his Guardian", "with"], ["The Guardian, alone", "alone"], ["In pieces", "sits"], ["The wheel", "wheel"], ["The wheel pushes back", "blocked"], ["The drain, by day", "dig"], ["The river, out", "cold"], ["The empty tunnel", "tube"]]: arow9.add_child(_button(tr(q[0]), func(): _porter(q[1])))
	var arow10 := HBoxContainer.new()
	arow10.add_theme_constant_override("separation", 8)
	box.add_child(arow10)
	arow10.add_child(_label(tr("The valley's secrets")))
	for q in [["The bank, with the lava going by", "bank"], ["The ravine, filled", "filled"], ["The crack in the tunnel", "crack"], ["An apple for Wenna", "apple"], ["The dry roots", "tree"], ["The last root", "last"], ["The spring", "spring"], ["The spout that won't have you near", "shy"]]: arow10.add_child(_button(tr(q[0]), func(): _vale(q[1])))
	# the trial house (docs/pisos.md): two floors in one map
	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 8)
	box.add_child(frow)
	frow.add_child(_label(tr("A house with two floors")))
	frow.add_child(_button(tr("From the street"), func(): _floors("street")))
	frow.add_child(_button(tr("From the bedroom"), func(): _floors("up")))
	frow.add_child(_button(tr("From the terrace"), func(): _floors("terrace")))
	frow.add_child(_button(tr("With a creature after you"), func(): _floors("chased")))
	# Rimewater, made again (v0.154)
	var rrow := HBoxContainer.new()
	rrow.add_theme_constant_override("separation", 8)
	box.add_child(rrow)
	rrow.add_child(_label(tr("Rimewater")))
	for q in [["The village", Vector2(112, 58)], ["Under the wall", Vector2(87, 56)], ["Where the ice is cut", Vector2(87, 32)], ["Over the wall", Vector2(76, 6.8)], ["The glass trees", Vector2(108, 32)], ["The lake", Vector2(111, 77)], ["The shore of the knocks", Vector2(120, 116)], ["The crevasse", Vector2(48, 105)], ["The stopped waterfall", Vector2(9, 76)], ["The road to the marsh", Vector2(190, 63.6)]]:
		rrow.add_child(_button(tr(q[0]), func():
			close()
			world.enter_zone("rime", q[1] * Heights.TILE)))
	# where a company of travellers can stop, in each of the five zones (v0.149)
	var fieldrow := HBoxContainer.new()
	fieldrow.add_theme_constant_override("separation", 8)
	box.add_child(fieldrow)
	fieldrow.add_child(_label(tr("The travellers' fields")))
	for q in [["In the quarry", "quarry"], ["In the marsh", "marsh"], ["On the Cinder Road", "cinder"], ["On the Galecrag", "crag"], ["In Rimewater", "rime"]]:
		fieldrow.add_child(_button(tr(q[0]), func():
			close()
			var edge: Array = JSON.parse_string(FileAccess.get_file_as_string("res://zones/%s.json" % q[1])).field.edge
			world.enter_zone(q[1], Vector2(edge[26], edge[27]))))
	# the Galecrag (v0.142), from its foot to its top
	var gcrow := HBoxContainer.new()
	gcrow.add_theme_constant_override("separation", 8)
	box.add_child(gcrow)
	gcrow.add_child(_label(tr("Galecrag")))
	for q in [["The road from Hollowmere", Vector2(136, 195.6)], ["The paved road", Vector2(121, 100)], ["The chasm", Vector2(56, 149)], ["In the cloud", Vector2(70, 114.6)], ["Over the cloud", Vector2(64, 91)], ["La Calma", Vector2(59, 74)], ["The high snow", Vector2(59, 41)], ["The Sky Spire", Vector2(31.4, 28)], ["The nest", Vector2(60, 24)]]:
		gcrow.add_child(_button(tr(q[0]), func():
			close()
			world.enter_zone("crag", q[1] * Heights.TILE)))
	# its first quest (v0.143)
	var gcrow2 := HBoxContainer.new()
	gcrow2.add_theme_constant_override("separation", 8)
	box.add_child(gcrow2)
	gcrow2.add_child(_label(tr("The mirror")))
	for q in [["Odo's cart", "first"], ["The bird in the meadow", "seen"], ["It lets you near", "hand"], ["The five mirrors", "mirrors"], ["The last mirror", "last"], ["The path through the cloud", "done"]]: gcrow2.add_child(_button(tr(q[0]), func(): _chick(q[1])))
	var kcrow := HBoxContainer.new()
	kcrow.add_theme_constant_override("separation", 8)
	box.add_child(kcrow)
	kcrow.add_child(_label(tr("The kite")))
	for q in [["A voice over the chasm", "first"], ["Catching the string", "kite"], ["The rope", "rope"], ["The boards", "boards"], ["The bridge is up", "done"], ["La Calma", "village"], ["Wren in Hollowmere", "down"]]: kcrow.add_child(_button(tr(q[0]), func(): _kite(q[1])))
	var sdrow := HBoxContainer.new()
	sdrow.add_theme_constant_override("separation", 8)
	box.add_child(sdrow)
	sdrow.add_child(_label(tr("The sled")))
	for q in [["Wren at home", "wren"], ["The race", "race"], ["The one that counts", "second"], ["She isn't talking", "sulk"], ["The sled is yours", "yours"], ["Brill's basket", "basket"]]: sdrow.add_child(_button(tr(q[0]), func(): _sled(q[1])))
	var sdrow2 := HBoxContainer.new()
	sdrow2.add_theme_constant_override("separation", 8)
	box.add_child(sdrow2)
	sdrow2.add_child(_label(tr("The Galecrag's secrets")))
	for q in [["The watchman's hut", "post"], ["The lookout", "lookout"], ["The hawks' crag", "hawks"], ["The snow on the pass", "snow"], ["Two shadows", "two"], ["The stone mage", "mage"]]: sdrow2.add_child(_button(tr(q[0]), func(): _gale(q[1])))
	var ncrow := HBoxContainer.new()
	ncrow.add_theme_constant_override("separation", 8)
	box.add_child(ncrow)
	ncrow.add_child(_label(tr("The nest")))
	for q in [["The Spire's door", "door"], ["Hesper", "hesper"], ["The nest", "first"], ["His hand", "hand"], ["The chain", "chain"], ["Hesper, afterwards", "tell"]]: ncrow.add_child(_button(tr(q[0]), func(): _nest(q[1])))
	var ncrow2 := HBoxContainer.new()
	ncrow2.add_theme_constant_override("separation", 8)
	box.add_child(ncrow2)
	for q in [["Corin on the last bridge", "corin"], ["The crown and the net", "trap"], ["Nailed", "nailed"], ["Set free", "loose"], ["Handed over", "sold"], ["With no wind left", "still"]]: ncrow2.add_child(_button(tr(q[0]), func(): _nest(q[1])))
	var strow := HBoxContainer.new()
	strow.add_theme_constant_override("separation", 8)
	box.add_child(strow)
	strow.add_child(_label(tr("The storm")))
	for q in [["What Dagny says", "dagny"], ["The long table", "table"], ["Wenna at the table", "wenna"], ["A handful of her field", "field"], ["The three bowls", "basins"], ["Hauling the nets", "nets"], ["Roofs and bridges", "ties"], ["The old cave", "cave"]]: strow.add_child(_button(tr(q[0]), func(): _storm(q[1])))
	var strow2 := HBoxContainer.new()
	strow2.add_theme_constant_override("separation", 8)
	box.add_child(strow2)
	for q in [["She flies", "flies"], ["The storm, all ready", "storm"], ["Two of them missing", "missing"], ["Half ready", "unready"], ["Nobody warned", "unwarned"], ["It rains", "ready"], ["It rains on three houses", "late"]]: strow2.add_child(_button(tr(q[0]), func(): _storm(q[1])))
	var skrow := HBoxContainer.new()
	skrow.add_theme_constant_override("separation", 8)
	box.add_child(skrow)
	skrow.add_child(_label(tr("After the bird")))
	for q in [["La Calma, in the rain", "calma"], ["Three houses", "three"], ["Those who went down", "down"], ["On the well", "well"], ["Rain on the ash", "ash"], ["Four days later", "greener"], ["Grass on the black", "black"], ["The feast with no wind", "feast"], ["The gale feather", "feather"]]: skrow.add_child(_button(tr(q[0]), func(): _skies(q[1])))
	# the mountain in small (docs/zona-stormcrag.md): ten heights, the cloud and the gusts
	var grow := HBoxContainer.new()
	grow.add_theme_constant_override("separation", 8)
	box.add_child(grow)
	grow.add_child(_label(tr("The windy mountain (a trial)")))
	for q in [["The meadow", Vector2(30, 92)], ["Under the cloud", Vector2(34, 63)], ["In the cloud", Vector2(12, 52)], ["Over the cloud", Vector2(18, 34)], ["The bridges", Vector2(19, 24)], ["The top", Vector2(28, 5)]]:
		grow.add_child(_button(tr(q[0]), func():
			close()
			world.enter_zone("gale", q[1] * Heights.TILE)))
	# the floors above the capital's houses (v0.114): your room, the belfry before and after Ottar's bell
	var urow := HBoxContainer.new()
	urow.add_theme_constant_override("separation", 8)
	box.add_child(urow)
	urow.add_child(_label(tr("Upstairs in the capital")))
	urow.add_child(_button(tr("Your room at the inn"), func(): _upstairs("room")))
	urow.add_child(_button(tr("The belfry, with the old bell"), func(): _upstairs("old")))
	urow.add_child(_button(tr("The belfry, with yours"), func(): _upstairs("new")))
	hide()


func _upstairs(what: String) -> void:
	close()
	if what == "room": Lamps._d().state = "done"
	else:
		Foundry._d().state = "done" if what == "new" else ""
		if what == "new" and Foundry._d().get("el", "") == "": Foundry._d().el = Save.d.first
		Homes._d().merge({"four": {}, "chain": -1e9, "rung": {}}, true)
	world.enter_zone("capgate", Settle.spot("capgate", "inn", 7.4, 8) if what == "room" else Settle.spot("capgate", "bell", 2.2, 4.6))
	Storeys.put(world.player, 1 if what == "room" else 2)


func _water(what: String) -> void:
	close()
	if what in ["desk", "stacks", "canal", "cave"]:
		var q: Array = {"desk": ["archive1", Vector2(700, 860)], "stacks": ["archive2", Vector2(576, 1372)], "canal": ["archive3", Vector2(384, 1536)], "cave": ["seacave", Vector2.ZERO]}[what]
		var z: Dictionary = WorldData.ZONES[q[0]]
		world.enter_zone(q[0], q[1] if q[1] != Vector2.ZERO else Vector2(z.spawn[0], z.spawn[1]))
		return
	var at := Vector2(47, 79) if what == "eels" else Vector2(108, 152)
	world.enter_zone("marsh", at * Heights.TILE)
	# on the nearest dry place, not in with them
	for d in range(48, 900, 24):
		for i in 24:
			var p := at * Heights.TILE + Vector2.from_angle(TAU * i / 24) * d
			if not WaterFoes.wet(p) and not Run.zone.bad_step(p, 16, 0, false):
				Run.P.position = p
				return


func _ash(what: String) -> void:
	close()
	var at: Array = {"farm": [38, 55], "camp": [82, 26], "springs": [102, 74], "village": [136, 72], "bridge": [171, 70.6], "lake": [160, 92], "door": [222, 74], "gate": [222, 54], "north": [189, 12], "sea": [207, 103]}[what]
	world.enter_zone("cinder", Vector2(at[0], at[1]) * Heights.TILE)


func _vale(what: String) -> void:
	close()
	AshSecrets.rehearse(world, what)


func _porter(what: String) -> void:
	close()
	Porter.rehearse(world, what)


func _spill(what: String) -> void:
	close()
	Spill.rehearse(world, what)


func _favour(what: String) -> void:
	close()
	Favour.rehearse(world, what)


func _missing(what: String) -> void:
	close()
	Missing.rehearse(world, what)


func _props(what: String, how: String) -> void:
	close()
	Props.rehearse(world, what, how)


func _thaw(what: String) -> void:
	close()
	Thaw.rehearse(world, what)


func _drop(what: String) -> void:
	close()
	Drop.rehearse(world, what)


func _smoke(what: String) -> void:
	close()
	Smoke.rehearse(world, what)


func _herd(what: String) -> void:
	close()
	Herd.rehearse(world, what)


func _storm(what: String) -> void:
	close()
	Storm.rehearse(world, what)


func _skies(what: String) -> void:
	close()
	Skies.rehearse(world, what)


func _nest(what: String) -> void:
	close()
	Nest.rehearse(world, what)


func _sled(what: String) -> void:
	close()
	Sled.rehearse(world, what)


func _gale(what: String) -> void:
	close()
	GaleSecrets.rehearse(world, what)


func _hire(what: String) -> void:
	close()
	Hired.rehearse(world, what)


func _coach(zone: String) -> void:
	close()
	Purse._d().coins = maxi(Purse.coins(), 200)
	for z in CoachData.STOPS: if not Save.d.went.has(z): Save.d.went.append(z)
	world.enter_zone(zone, Vector2(CoachData.STOPS[zone].at[0], CoachData.STOPS[zone].at[1] + 46))


func _guild(what: String) -> void:
	close()
	Adventurers.rehearse(world, what)


func _rime(what: String) -> void:
	close()
	RimeSecrets.rehearse(world, what)


func _kite(what: String) -> void:
	close()
	Kite.rehearse(world, what)


func _chick(what: String) -> void:
	close()
	Chick.rehearse(world, what)


func _spout(what: String) -> void:
	close()
	Spout.rehearse(world, what)


func _flow(what: String) -> void:
	close()
	Flow.rehearse(world, what)


func _marsh(what: String) -> void:
	close()
	var at = {"quay": [114, 77], "monks": [100, 145.6], "light": [201.4, 74.6], "bar": [150, 160.4], "window": [172, 119], "cliff": [90, 175.6]}.get(what)
	if at == null and not Tide.on(world.zone): at = [96, 72]
	if at != null: world.enter_zone("marsh", Vector2(at[0], at[1]) * Heights.TILE)
	# (where only a boat takes you, one waits)
	if what in ["monks", "bar"]: Tide.w.boats[1].p = Tide._afloat(world.player.position)
	if what in ["low", "high"]: Tide.set_high(what == "high")


func _floors(what: String) -> void:
	close()
	var at: Vector2 = {"street": Vector2(600, 744), "up": Vector2(560, 560), "terrace": Vector2(900, 470), "chased": Vector2(600, 540)}[what]
	world.enter_zone("floors", at)
	Storeys.put(world.player, 1 if what in ["up", "terrace"] else 0)
	if what != "chased": return
	var e := Enemy.make("pebble", Vector2(720, 590), 1)
	e.aggro = true
	world.add_creature(e)


func _sinking(what: String) -> void:
	close()
	Sinking.rehearse(world, what)


func _beacon(what: String) -> void:
	close()
	Beacon.rehearse(world, what)


func _hermit(what: String) -> void:
	close()
	Hermit.rehearse(world, what)


func _surge(what: String) -> void:
	close()
	Surge.rehearse(world, what)


func _knell(what: String) -> void:
	close()
	Knell.rehearse(world, what)


func _witch(what: String) -> void:
	close()
	Witch.rehearse(world, what)


func _reeds(what: String) -> void:
	close()
	ReedNight.rehearse(world, what)


func _sill(what: String) -> void:
	close()
	Sill.rehearse(world, what)


func _signe(what: String) -> void:
	close()
	Signe.rehearse(world, what)


func _door(what: String) -> void:
	close()
	OpenDoor.rehearse(world, what)


func _quarry(what: String) -> void:
	close()
	Quarry.rehearse(world, what)


func _hush(what: String) -> void:
	close()
	Hush.rehearse(world, what)


func _karma(n: float) -> void:
	Karma.shift(n)
	Run.toast(tr("Karma: {band} ({n})").format({"band": tr(Karma.band()[1]), "n": roundi(Karma.value())}), Look.GOLD)


func _word(kind: String) -> void:
	Karma.word(Save.d.zone, kind, 30)
	Run.toast(tr("Here: {stage}").format({"stage": tr(Karma.stage(Save.d.zone)[2])}), Look.GOLD)


func _label(t: String) -> Label:
	var l := Label.new()
	l.text = t
	return l


func _options(ids: Array, name_of: Callable) -> OptionButton:
	var o := OptionButton.new()
	for id in ids:
		o.add_item(name_of.call(id))
		o.set_item_metadata(o.item_count - 1, id)
	return o


func _button(t: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.pressed.connect(f)
	return b


func _pick(o: OptionButton, id) -> void:
	for k in o.item_count:
		if o.get_item_metadata(k) == (id if id != null else ""): o.select(k)


func open() -> void:
	for i in 4:
		var s: Dictionary = Save.d.slots[i]
		_pick(_slot_el[i], s.el)
		_pick(_slot_form[i], s.form)
		_pick(_slot_inf[i], s.get("inf"))
	_assist.button_pressed = Save.settings.get("aimAssist", true)
	_used = true
	show()
	Run.mode = "menu"
	_first.grab_focus()


func close() -> void:
	hide()
	Run.mode = "play"
	closed.emit()


func _unhandled_input(e: InputEvent) -> void:
	if visible and (e.is_action_pressed("debug") or e.is_action_pressed("ui_cancel")):
		close()
		get_viewport().set_input_as_handled()


## Mastery, milestones and slots as chosen. Infusions carry the infused element's first milestones that are on.
func _apply() -> void:
	var d := Save.d
	var L := int(_level.value)
	var pick: String = _picks.get_selected_metadata()
	for id in Magic.ALL_IDS: d.xp[id] = Rules.xp_for_level(id, mini(L, Magic.deep_max(id))) + 1
	d.seen = Magic.ALL_IDS.duplicate()
	d.picks = {}
	if pick != "none":
		var i := 0 if pick == "first" else 1
		for id in Magic.ALL_IDS:
			for m in Magic.def(id).miles: d.picks["%s:m%d" % [id, m[0]]] = i
			for lv in Magic.choice_levels(id): d.picks["%s:%d" % [id, lv]] = i
	Rules.invalidate()
	for s in 4:
		var el: String = _slot_el[s].get_selected_metadata()
		var form: String = _slot_form[s].get_selected_metadata()
		var inf: String = _slot_inf[s].get_selected_metadata()
		var slot := {"el": el if el != "" else null, "form": form if form != "" else null}
		if inf != "" and inf != el:
			var carry := []
			for m in Magic.def(inf).miles:
				for o in Magic.mile_opts(m):
					if Rules.mile(inf, o[0]) and carry.size() < Rules.carry_max(inf): carry.append(o[0])
			slot.inf = inf
			slot.carry = carry
		d.slots[s] = slot
		Spells.release(s)
	Rules.invalidate()
	Rules.reset_announced()
	Save.save()
	Run.toast(tr("Test setup applied."), Look.GOLD)


## A group of creatures where you aim, the way the parity tests set them out.
func _spawn(tier: String) -> void:
	var P := world.player
	var dir := (P.aim - P.position).normalized()
	if dir == Vector2.ZERO: dir = Vector2.RIGHT
	var at := P.position + dir * 220
	var lv: int = Rules.zone_levels(world.zone.id)[1]
	var made := []
	if tier == "boss": made.append(Enemy.make("stoneheart", at, lv, "boss"))
	else:
		for off in [Vector2(0, 0), Vector2(40, 30), Vector2(80, -30), Vector2(30, -80)]:
			made.append(Enemy.make("pebble", at + off.rotated(dir.angle()), lv, "elite" if tier == "elite" and off == Vector2.ZERO else "normal"))
	for e: Enemy in made:
		if not _fight.button_pressed: e.make_dummy()
		world.add_creature(e)


## One that stands seven squares away, where you aim, and throws orbs of `el` at you (Clashes).
func _thrower(el: String) -> void:
	var P := world.player
	var dir := (P.aim - P.position).normalized()
	if dir == Vector2.ZERO: dir = Vector2.RIGHT
	world.add_creature(Clashes.thrower(el, P.position + dir * 7 * 48, Rules.zone_levels(world.zone.id)[1]))
	close()


func _clear() -> void:
	# (a trouble's stand-in stays: it is how spells reach the trouble, not a creature)
	for e in Run.E:
		if not e.trouble: e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble)


func _process(_dt: float) -> void:
	if _used and _free_mana.button_pressed and world and world.player and Run.mode == "play": world.player.mana = world.player.max_mana


## Keep this moment as a test save (godot/tests/saves/), so a test can start right here instead of playing to it.
func _save_test_start() -> void:
	var dir := ProjectSettings.globalize_path("res://tests/saves/")
	DirAccess.make_dir_recursive_absolute(dir)
	var t := Time.get_datetime_dict_from_system()
	var name := "here-%04d%02d%02d-%02d%02d%02d" % [t.year, t.month, t.day, t.hour, t.minute, t.second]
	var f := FileAccess.open(dir + name + ".json", FileAccess.WRITE)
	if f == null:
		Run.toast(tr("Could not write the test save."), Color("#ff8f8f"))
		return
	var d: Dictionary = Save.d.duplicate(true)
	d.px = world.player.position.x
	d.py = world.player.position.y
	f.store_string(JSON.stringify(d, " "))
	Run.toast(tr("Saved as test start: {name}").format({"name": name}), Look.GOLD)


## Three potions of each: a good one and two watered.
func _potions() -> void:
	for what in Purse.POTS:
		for k in Purse.most(): Purse.add(what, "herbal" if Purse.carries(what) == 0 else "watered")

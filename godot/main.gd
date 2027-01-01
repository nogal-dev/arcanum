extends Node
## Boot: the world, the HUD over it and the title screen. Started with `-- --test <name>`, it runs that test from
## tests/ instead of waiting for a player (see docs/godot-port.md, Testing).

var world: GameWorld
var hud: Hud
var menus: Menus
var book: Book
var debug: DebugPanel
var dialog: DialogBox
var front: FrontView
var paper: PaperView
var birth: SpellBirth


func _ready() -> void:
	world = GameWorld.new()
	world.name = "World"
	add_child(world)
	var layer := CanvasLayer.new()
	layer.name = "Interface"
	add_child(layer)
	hud = Hud.new()
	hud.world = world
	layer.add_child(hud)
	book = Book.new()
	book.world = world
	book.options.connect(_book_options)
	book.quit_to_title.connect(to_title)
	layer.add_child(book)
	menus = Menus.new()
	menus.play.connect(_on_play)
	menus.closed.connect(_options_closed)
	layer.add_child(menus)
	dialog = DialogBox.new()
	layer.add_child(dialog)
	front = FrontView.new()
	layer.add_child(front)
	paper = PaperView.new()
	layer.add_child(paper)
	birth = SpellBirth.new()
	layer.add_child(birth)
	book.birth = birth
	layer.add_child(NamePad.new())
	layer.add_child(RestView.new())
	layer.add_child(WaitView.new())
	layer.add_child(ChoiceView.new())
	debug = DebugPanel.new()
	debug.world = world
	layer.add_child(debug)

	var args := OS.get_cmdline_user_args()
	var i := args.find("--test")
	if i >= 0:
		Sound.mute_all(not args.has("--sound"))
		var test: Node = load("res://tests/runner.gd").new()
		test.name = "Test"
		add_child(test)
		test.start(self, args[i + 1] if i + 1 < args.size() else "")


## A deed just written: the book opens on it a moment later, after the celebration.
func _process(dt: float) -> void:
	if Run.front_now != "" and Run.mode == "play":
		front.open(Run.front_now)
		Run.front_now = ""
	if not Run.talk_now.is_empty() and Run.mode == "play" and Run.time >= float(Run.talk_now.at):
		var who: String = Run.talk_now.npc
		Run.talk_now = {}
		dialog.open(who)
	if Run.open_deed.is_empty() or Run.mode != "play": return
	Run.open_deed.t -= dt
	if Run.open_deed.t <= 0:
		var id: String = Run.open_deed.id
		Run.open_deed = {}
		book.open_deed(id)


func _on_play() -> void:
	menus.hide()
	Run.mode = "play"
	world.begin()


## Back to the title, saving first.
func to_title() -> void:
	Save.save()
	Sound.quiet_loops()
	Run.mode = "start"
	Run.quiet = false
	menus.from_book = false
	menus.view = "title"
	menus.show()
	menus.refresh()


## Options from the cover: the options page over the world, then back to the cover.
func _book_options() -> void:
	book.hide()
	menus.from_book = true
	menus.view = "options"
	menus.show()
	menus.refresh()


func _options_closed() -> void:
	menus.hide()
	menus.from_book = false
	book.show()
	book.refresh()


func _unhandled_input(e: InputEvent) -> void:
	if Run.mode != "play": return
	var done := true
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.hit(e.position) != "":
		# a click on the interface does what it shows, and casts nothing until the button is let go
		var act := hud.hit(e.position)
		Run.eat_click = true
		if act == "card": Run.card = {}
		elif act == "journal": book.open_section("journal")
	elif Rest.on() and RestView.me.takes(e): pass
	# conjuring: while its ring is up, it takes the key, the click, back and Tab
	elif Grip.putting() and e.is_action_pressed("cast_1"): Grip.press()
	elif Grip.putting() and e.is_action_pressed("conjure_back"): Grip.cancel()
	# (on the mouse the right button casts, which has its own answer)
	elif Grip.busy() and e.is_action_pressed("conjure_back") and not e is InputEventMouseButton: Grip.let_go()
	elif e.is_action_pressed("conjure") and Grip.carrying(): Grip.full()
	elif e.is_action_pressed("conjure") and Tide.aboard(): Run.toast(tr(TideData.NO_CONJURING), Color("#c99a66"))
	elif e.is_action_pressed("conjure"):
		Grip.let_go()
		Conjure.press()
	elif Conjure.is_open() and e.is_action_pressed("conjure_back"): Conjure.back()
	elif Conjure.is_open() and e.is_action_pressed("conjure_verb"): Conjure.next()
	elif Conjure.is_open() and e.is_action_pressed("cast_1"): Conjure.click()
	elif Conjure.is_open() and (e.is_action_pressed("book") or e.is_action_pressed("ui_cancel")): Conjure.close()
	elif not Conjure.is_open() and e.is_action_pressed("drink_life"): Purse.drink("life")
	elif not Conjure.is_open() and e.is_action_pressed("drink_mana"): Purse.drink("mana")
	elif not Conjure.is_open() and e.is_action_pressed("belt"): Artifacts.use()
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("chest:"): Chests.open(Run.talk_to.substr(6))
	elif e.is_action_pressed("interact") and Run.talk_to == "behind":
		Sight.take()
		dialog.open("foe")
	elif e.is_action_pressed("interact") and Run.talk_to == "chisels": RuneTrial.take_chisels()
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("vane:"): Spire.turn_vane(int(Run.talk_to.substr(5)))
	elif e.is_action_pressed("interact") and (Run.talk_to.begins_with("sluice:") or Run.talk_to.begins_with("bellows:") or Run.talk_to == "lever"): Forge.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to == "grip": Grip.press()
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("deep:"): Deep.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("archive:look:"): front.open(Run.talk_to.get_slice(":", 2))
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("archive:"): Archive.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("tide:"): Tide.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("paper:"): paper.open(Run.talk_to.substr(6))
	elif e.is_action_pressed("interact") and Run.talk_to == "fire":
		if Gossip.told() and Daytime.bars() == "": WaitView.me.ask()
		else: Gossip.sit()
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("rest:"): Rest.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("wait:"): WaitView.me.ask()
	elif e.is_action_pressed("interact") and WaitView.BEDS.has(Run.talk_to): WaitView.me.ask(Run.talk_to)
	elif e.is_action_pressed("interact") and (Run.talk_to.begins_with("lamps:") or Run.talk_to == "hush:seal"): dialog.open(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("home:") and Run.talk_to != "home:bell": Homes.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("enter:"): Portals.enter(world, int(Run.talk_to.substr(6)))
	elif e.is_action_pressed("interact") and Run.talk_to == "hush:ledger": front.open("ledger")
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("quarry:"): Quarry.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("signe:"): Signe.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("sinking:"): Sinking.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("reeds:") and Run.talk_to != "reeds:chief": ReedNight.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("beacon:") and Run.talk_to != "beacon:lisle": Beacon.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("hermit:"): Hermit.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("flow:"): Flow.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("spout:"): Spout.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("chick:"): Chick.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("kite:"): Kite.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("sled:"): Sled.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("gale:"):
		var thing := Run.talk_to
		if thing == "gale:book": paper.open("watch")
		if thing == "gale:look": front.open("lookout")
		if thing == "gale:carter" and not GaleSecrets._of("carter", false): paper.open("delivery")
		GaleSecrets.use(thing)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("nest:") and Run.talk_to != "nest:chain": Nest.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("calma:"): Calma.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("skies:"): Skies.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("storm:"):
		var sat := Storm.use(Run.talk_to)
		if sat != "": dialog.open(sat)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("prep:"): Prep.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("basins:"): Basins.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("spill:"): Spill.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("porter:"): Porter.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("vale:"): AshSecrets.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("favour:"): Favour.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("drop:"): Drop.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("thaw:"): Thaw.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("missing:"): Missing.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("props:"): Props.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("rime:"):
		var under := RimeSecrets.use(Run.talk_to)
		if under != "": dialog.open(under)
	elif e.is_action_pressed("interact") and Run.talk_to == "hired:talk": dialog.open("hired:talk")
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("adv:"):
		var whom := Adventurers.use(Run.talk_to)
		if whom != "": dialog.open(whom)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("smoke:"):
		if Run.talk_to == "smoke:letter": paper.open("letter")
		Smoke.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("surge:hand"): Surge.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("knell:"): Knell.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("witch:") and Run.talk_to != "witch:talk": Witch.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("sill:"): Sill.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("secret:"):
		var what: String = Run.talk_to
		QuarrySecrets.use(what)
		if what == "secret:chest": paper.open("turns")
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("night:") and Run.talk_to != "night:rook": OpenDoor.use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("hush:"): (Cellar if Cellar.on(Run.zone) else Hush).use(Run.talk_to)
	elif e.is_action_pressed("interact") and Run.talk_to.begins_with("door:"): Settle.use_door(int(Run.talk_to.substr(5)))
	elif e.is_action_pressed("interact") and Run.talk_to != "": dialog.open(Run.talk_to)
	elif e.is_action_pressed("debug"): debug.open()
	elif e.is_action_pressed("book"): book.open_cover()
	elif e.is_action_pressed("book_open"): book.open_section(book.sec)
	elif e.is_action_pressed("book_spells"): book.open_section("spells")
	elif e.is_action_pressed("book_self"): book.open_section("self", "tree" if Rules.points_free() > 0 else "")
	elif e.is_action_pressed("book_journal"): book.open_section("journal")
	else: done = false
	if done: get_viewport().set_input_as_handled()


## The window is closed: the game is saved, also with the book, a talk or anything else open (only the title has nothing to save).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and Run.mode != "start": Save.save()

extends RefCounted
## The world in the Godot version: villagers and talking, every quest from Warden Tobin taken and turned in, Old
## Maren's lessons, the four dungeons (sealed floors, darkness, hazards, masters and seals), and a walk through every
## exit of every zone, checking each one leads somewhere you can stand.

var t
var world: GameWorld
var P: Player


## Each part starts from its own test save (godot/tests/saves/), so it checks one thing without playing up to it.
## Run one part alone: node tools/godot/test.mjs world <part>
const PARTS := ["village", "quest1", "maren", "dungeons", "quest4", "exits"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _setup() -> void:
	world = t.main.world
	P = world.player


## Hollowmere: six villagers; close to Tobin you can talk, and his first quest is taken and pinned.
func _village() -> void:
	await t.from_save("new", "hub", Vector2(1310, 1140))
	_setup()
	var dlg: DialogBox = t.main.dialog
	var npcs: Array = world.zone.def.npcs
	t.check(npcs.size() == 6 and world.zone.get_node("Marks")._people.size() == 6, "six villagers stand in Hollowmere, drawn from the Cartographer")
	await t.step(2)
	t.check(Run.talk_to == "tobin", "close to Tobin, you can talk to him")
	await t.shot("v052-village.png")
	_press("interact")
	await t.step(2)
	t.check(dlg.visible and Run.mode == "menu", "the dialogue opens and the game waits")
	t.check(Run.quiet, "the world dims and the HUD hides")
	t.check(dlg._theirs.texture != null and dlg._mine.texture != null, "Tobin stands at the left and your mage at the right, seen from the front")
	t.check(dlg._text.visible_ratio < 1 and dlg._opts.get_child(0).disabled, "his words write themselves, and the answers wait")
	await t.shot("v064-dialog-talking.png")
	await t.step(90)
	t.check(dlg._text.visible_ratio >= 1 and not dlg._opts.get_child(0).disabled and dlg._mine.modulate.r > .9, "then it is your turn: your mage lights up")
	await t.shot("v064-dialog.png")
	_pick(dlg, 0)  # Accept
	await t.step(2)
	t.check(Save.d.quests.has("q1") and Save.d.quests.q1.state == "active", "quest 1 accepted")
	t.check(Save.d.pinned.has("q1"), "and pinned to the top right")
	t.check(not dlg.visible and Run.mode == "play" and not Run.quiet, "the dialogue closed, and the HUD is back")


## Quest 1: twelve kills on a road finish it, its card flies up, and Tobin pays.
func _quest1() -> void:
	await t.from_save("new", "cinder", Vector2.ZERO, {"quests": {"q1": {"state": "active", "n": 0}}, "pinned": ["q1"]})
	_setup()
	for e in Run.E.slice(0, 12): e.hp = 0
	await t.step(2)
	t.check(Save.d.quests.q1.state == "ready", "12 kills on the Cinder Road finish quest 1: %s" % Quests.progress("q1"))
	await t.step(20)
	await t.shot("v052-quest-done.png")
	await t.step(400)
	t.check(Run.flights.is_empty() and Run.toasts.filter(func(x): return x.get("quest", "") != "").is_empty(), "its notification flew up to its card")
	await t.from_save("q1-ready")
	_setup()
	await _turn_in("q1")
	await _accept("q2")


## After a road guardian falls (quest 2), Old Maren teaches a second element.
func _maren() -> void:
	await t.from_save("q2-done", "hub", Vector2(1968, 1150))
	_setup()
	var dlg: DialogBox = t.main.dialog
	var had := MagicData.BASE_ELS.filter(func(el): return Rules.unlocked(el)).size()
	dlg.open("maren")
	await t.step(1)
	var labels := dlg._opts.get_children().map(func(b): return b.text)
	t.check(labels.any(func(x): return x.contains(tr("Learn {el}").format({"el": tr("Earth")}))), "Maren offers a second element: %s" % ", ".join(labels))
	_pick(dlg, labels.find(labels.filter(func(x): return x.contains(tr("Earth")))[0]))
	await t.step(2)
	t.check(MagicData.BASE_ELS.filter(func(el): return Rules.unlocked(el)).size() == had + 1, "and teaches it")
	dlg.close()


## The four dungeons: floors sealed until cleared, dark, each with its hazard; masters give seals and count for quest 3.
func _dungeons() -> void:
	await t.from_save("dungeons")
	_setup()
	for d in WorldData.DUNGEONS:
		await _dungeon(d)
	t.check(Save.d.seals.size() == 4, "the four masters gave four seals: %s" % ", ".join(Save.d.seals))
	t.check(Save.d.quests.q3.state == "ready", "a dungeon master counts for quest 3")
	await _turn_in("q3")


## Quest 4: all four road guardians; then Tobin has nothing left to ask.
func _quest4() -> void:
	await t.from_save("q4")
	_setup()
	for z in ["quarry", "cinder", "marsh", "crag"]: await _kill_boss(z)
	t.check(Save.d.quests.q4.state == "ready", "all four road guardians: quest 4 done (%s)" % Quests.progress("q4"))
	await _turn_in("q4")
	var dlg: DialogBox = t.main.dialog
	dlg.open("tobin")
	await t.step(1)
	t.check(dlg._text.text == tr("You have done more for this valley than I could ask. Out there, it all grows wilder with every dungeon that falls; take care."), "Tobin has nothing left to ask")
	dlg.close()


## Every exit of every zone leads somewhere you can stand.
func _exits() -> void:
	await t.from_save("late")
	_setup()
	var bad := []
	var n := 0
	for id in WorldData.ZONES:
		for ex in WorldData.ZONES[id].exits:
			n += 1
			if not WorldData.ZONES.has(ex.to):
				bad.append("%s → %s (no such zone)" % [id, ex.to])
				continue
			world.enter_zone(ex.to, Vector2(ex.tx, ex.ty))
			await t.step(1)
			if world.zone.bad_step(Vector2(ex.tx, ex.ty), P.r): bad.append("%s → %s at (%d, %d) is inside a solid" % [id, ex.to, ex.tx, ex.ty])
	t.check(bad.is_empty(), "all %d exits lead to open ground%s" % [n, (": " + "; ".join(bad)) if bad else ""])


func _press(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)


func _pick(dlg: DialogBox, i: int) -> void:
	var bs := dlg._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())
	bs[i].pressed.emit()


func _accept(id: String) -> void:
	var dlg: DialogBox = t.main.dialog
	dlg.open("tobin")
	await t.step(1)
	_pick(dlg, 0)
	await t.step(1)
	t.check(Save.d.quests.has(id) and Save.d.quests[id].state == "active", "quest %s accepted" % id)


func _turn_in(id: String) -> void:
	var dlg: DialogBox = t.main.dialog
	var q := Quests.def(id)
	var lvl: int = Save.d.lvl
	var cxp: int = Save.d.cxp
	dlg.open("tobin")
	await t.step(1)
	_pick(dlg, 0)
	await t.step(1)
	t.check(Save.d.quests[id].state == "done" and not Save.d.pinned.has(id) and (Save.d.lvl > lvl or Save.d.cxp >= cxp + q.xp), "quest %s turned in for %d experience" % [id, q.xp])
	dlg.close()


func _kill_boss(zone_id: String) -> void:
	var z: Dictionary = WorldData.ZONES[zone_id]
	world.enter_zone(zone_id, Vector2(z.spawn[0], z.spawn[1]))
	await t.step(2)
	for e in Run.E:
		if e.tier == "boss": e.hp = 0
	await t.step(2)


## One dungeon: each floor's way up is sealed until every creature is gone; the master gives its seal.
func _dungeon(d: Dictionary) -> void:
	var key: String = d.key
	var seals: int = Save.d.seals.size()
	for n in range(1, 5):
		# the Sky Spire is our own since v0.72 (no seals on the floors, no old gusts): tests/spire.gd plays it whole;
		# here only its master, on the summit
		if key == "spire":
			world.enter_zone("spireboss", Spire.at(SpireData.FLOORS[5].summit.arrive))
			await t.step(2)
			for e in Run.E:
				if e.trouble == "": e.hp = 0
			await t.step(2)
			break
		# the Ember Forge's floors are our own since v0.77: tests/forge.gd plays them, here only the Forgemother
		if key == "forge" and n < 4: continue
		# so is Stoneheart Deep's first since v0.87 (tests/deep.gd); under the slab, the old ones for now
		if key == "deep" and n == 1: continue
		# and the Drowned Archive's three since v0.91 and v0.93 (tests/archive.gd)
		if key == "archive" and n < 4: continue
		var id := "%s%d" % [key, n] if n < 4 else key + "boss"
		world.enter_zone(id, Vector2(700, 860) if key != "forge" else Forge.at(ForgeData.FLOORS[5].up.at) + Vector2(0, -120))
		await t.step(2)
		var z: Dictionary = world.zone.def
		t.check(z.get("dark", false) and Run.E.size() > 0, "%s: dark, %d creatures" % [Zone.shown_name(z), Run.E.size()])
		if n == (3 if key == "spire" else 4 if key == "archive" else 2 if key == "deep" else 1): await _hazard(d.hazard)
		if n == 2 and key == "deep":
			P.hp = P.max
			await t.shot("v052-dungeon.png")
		if n < 4:
			# walking into the way up while creatures remain: sealed
			var up: Dictionary = z.exits.filter(func(x): return x.get("sealed", false))[0]
			for e in Run.E: e.make_dummy()
			t.teleport(Vector2(up.x + up.w / 2, up.y + up.h + 20))
			world.test_input = {"move": Vector2.UP, "slots": [false, false, false, false], "aim": P.position}
			await t.step(20)
			t.check(world.zone.id == id, "the way up is sealed while creatures remain")
			for e in Run.E: e.hp = 0
			await t.step(2)
			t.teleport(Vector2(up.x + up.w / 2, up.y + up.h + 20))
			await t.step(30)
			world.test_input = {}
			t.check(world.zone.id == up.to, "cleared, it opens: on to %s" % up.to)
		else:
			if key == "forge":
				P.hp = P.max
				for e in Run.E: e.aggro = true
				await t.step(60)
				await t.shot("v052-boss-room.png")
			for e in Run.E: e.hp = 0
			await t.step(2)
	t.check(Save.d.seals.size() == seals + 1, "%s's master gave its seal" % tr(d.name))
	P.hp = P.max


## Each dungeon's own danger.
func _hazard(h: String) -> void:
	match h:
		"rockfall", "eruption":
			Run.haz_t = 0
			await t.step(2)
			t.check(Run.TE.any(func(x): return x.get("hazard", false) and x.el == ("earth" if h == "rockfall" else "fire")), "%s: the floor warns where it will strike" % h)
		"tide":
			Run.tide.phase = 9.95
			await t.step(6)
			t.check(Run.tide.high and P.st.water > 0, "the tide rises and soaks you off the platforms")
			t.check(P.tide_slows(), "and slows you")
			await t.shot("v052-tide.png")
			var q: Array = world.zone.def.platforms[2]
			t.teleport(Vector2(q[0] + q[2] / 2, q[1] + q[3] / 2))
			await t.step(2)
			t.check(not P.tide_slows(), "on a platform you stand dry")
			Run.tide.phase = 0
		"gust":
			Run.gust = {"t": 0.0, "warn": 0.0, "dx": 0.0, "dy": 0.0}
			await t.step(2)
			t.check(Run.gust.warn > 0, "a gust is coming: the warning shows its way")
			var before := P.position
			await t.step(90)
			t.check(P.position.distance_to(before) > 40 or Run.gust.t <= 4.2, "and it pushes you: %.0f units" % P.position.distance_to(before))
			var pit: Array = world.zone.def.pits[0]
			var hp := P.hp
			t.teleport(Vector2(pit[0], pit[1]))
			await t.step(2)
			t.check(P.hp < hp and P.position.distance_to(Vector2(700, 860)) < 40, "falling through a gap hurts and puts you back at the stairs")

extends RefCounted
## v0.73: sound. Every sound in the table has its files; casting, hitting, the book and walking ask for their sounds;
## the Sky Spire's wind, gusts, bells and grille sound where they should. Tests run muted (pass --sound to hear).
## Run one part alone: node tools/godot/test.mjs sound <part>

const PARTS := ["files", "fight", "spire"]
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


func _files() -> void:
	var missing := []
	for id in SoundData.SOUNDS:
		if id == "organ":
			for k in 4:
				if Sound._variants("organ_%d" % k).is_empty(): missing.append("organ_%d" % k)
		elif Sound._variants(id).is_empty(): missing.append(id)
	t.check(missing.is_empty(), "every sound in the table has its files: missing %s" % [missing])
	t.check(Sound._variants("step").size() >= 5, "footsteps have many variants: %d" % Sound._variants("step").size())


func _fight() -> void:
	await t.from_save("late", "quarry", Vector2(3840, 1700))
	var world: GameWorld = main.world
	var P: Player = world.player
	for e in Run.E:
		if e.trouble == "": e.hp = 0
	await t.step(2)
	Sound.played.clear()
	P.aim = P.position + Vector2(180, 0)
	main.debug._spawn("normal")
	await t.step(2)
	var foe: Enemy = Run.E.filter(func(x): return x.trouble == "" and x.hp > 0)[0]
	foe.position = P.position + Vector2(180, 0)
	var el: String = Save.d.slots[0].el  # (whatever the save's first slot holds)
	Run.cds[0] = 0
	P.mana = P.max_mana
	foe.stun = 9.0
	world.test_input = {"slots": [true, false, false, false], "aim": foe.position}
	await t.step(2)
	world.test_input = {"slots": [false, false, false, false], "aim": foe.position}
	await t.step(80)
	await t.step(120)
	t.check(Sound.played.get("cast", 0) >= 1, "casting asks for its sound")
	t.check(Sound.played.get("hit_" + el, 0) >= 1, "a spell striking asks for its element's sound (%s)" % el)
	# walking makes footsteps
	world.test_input = {"move": Vector2(-1, 0)}
	await t.step(90)
	world.test_input = {}
	t.check(Sound.played.get("step", 0) >= 3, "walking a second makes footsteps: %d" % Sound.played.get("step", 0))
	# the book
	main.book.open_section("self")
	await t.step(20)
	main.book.close()
	await t.step(30)
	t.check(Sound.played.get("book_open", 0) == 1 and Sound.played.get("book_close", 0) == 1, "the book opens and closes with its sounds")


func _spire() -> void:
	await t.from_save("late", "spire4", SpireData.C + Vector2(0, 200), {"spire": {}})
	for e in Run.E:
		if e.trouble == "": e.hp = 0
	await t.step(3)
	t.check(Sound.looping("spire_wind"), "the Spire's wind is always sounding")
	Sound.played.clear()
	Spire.w.t = 0.0
	Spire.w.heard = ""
	await t.step(int((SpireData.WARN + .3) * 60))
	t.check(Sound.played.get("gust_warn", 0) >= 1 and Sound.played.get("gust", 0) >= 1, "a gust whistles as it gathers, then rushes")
	Spire.w.tune.play = -1.0
	Spire.hit(Spire.w.bells[0].e, "wind", "ball")
	t.check(Sound.played.get("bell", 0) >= 1, "a bell rung by wind sounds")
	await t.from_save("late", "quarry", Vector2(3840, 1700))
	await t.step(80)
	t.check(not Sound.looping("spire_wind"), "leaving the Spire, its wind fades away")

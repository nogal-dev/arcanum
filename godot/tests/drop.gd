extends RefCounted
## "A drop" (v0.155): its people's places, the wall seen from the front, the fish, and how it looks.
## node tools/godot/test.mjs drop [places | wall | fish | book | look] [es]

const PARTS := ["places", "wall", "fish", "book", "look"]
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	t.main.world.test_input = {}


func _go(what: String) -> void:
	await t.from_save("mid", "rime", Drop.sq([96, 57]), {})
	Drop.rehearse(t.main.world, what)
	Rules.invalidate()
	await t.step(40)


func _places() -> void:
	await _go("first")
	var z: Zone = Run.zone
	for n in z.def.npcs:
		if n.id in ThawData.PERSON.values(): continue      # (still in the ice)
		for f in [Vector2(n.x, n.y)] + ([Drop.sq(DropData.RALLY[n.id])] if DropData.RALLY.has(n.id) else []) + ([Drop.home(n.id)] if Drop.home(n.id) != null else []):
			t.check(not z.bad_step(f, 12), "%s can stand at %s" % [n.id, f / 48])
	for q in [["the pail", DropData.PAILS[0]], ["the fish", DropData.FISH], ["the bell", [105.7, 57.0]], ["before Yrsa", DropData.BEFORE_YRSA]]: t.check(not z.bad_step(Drop.sq(q[1]), 12), "%s is where you can get" % q[0])
	for i in 8: t.check(Drop.near(Drop.sq([88.0, 49.0 + i * 1.7])) == "drop:wall", "the wall answers at %.1f" % (49.0 + i * 1.7))
	t.check(not Run.trouble.has("def"), "and the well waits")
	Drop._d().state = "done"
	Drop._d().told = "some"
	t.check(not Drop.waits("frozenwell") and Drop.home("ilse") == null, "until it is over, and then she goes back to it")


func _open(x: float) -> void:
	Run.P.position = Drop.sq([88.0, 62 - x / DropData.WIDE * 14])
	await t.step(8)
	t.check(Run.talk_to == "drop:wall", "at the wall (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(24)


## Rub to and fro over a place of the wall, with the button held.
func _rub(s, p: Vector2, r: float, times := 9) -> void:
	Input.action_press("interact")
	for k in times:
		for i in 13:
			s.hand = p - Vector2(s.cam, 0) + Vector2(lerpf(-r, r, i / 12.0) * (1 if k % 2 == 0 else -1), lerpf(-r, r, (k % 9) / 8.0))
			await t.step(1)
	Input.action_release("interact")
	await t.step(2)


func _wall() -> void:
	await _go("paper")
	Drop._d().found = []
	await _open(1080)
	var s = t.main.front.scene
	t.check(s != null and s.what == "wall", "the wall, from the front")
	if s == null: return
	t.check(absf(s.cam - 120) < 140, "it opens where you stand (%.0f)" % s.cam)
	t.check(s.covered("solveig") > s.SEEN, "you can't see her yet (%.2f)" % s.covered("solveig"))
	Pulse.w.t = 2.0
	await _rub(s, s.on_him("solveig", s.FACE), 130, 18)
	t.check(s.found("solveig"), "rubbing by hand, you find her (%.2f)" % s.covered("solveig"))
	await t.shot("drop-hand.png")
	# warm water on the watch
	s.cam = 1900.0
	s.hand = s.on_him("carter", Vector2(360, 420)) - Vector2(s.cam, 0)
	t.check(s.conjure("sand") == DropWords.NOTHING and not s.found("carter"), "sand does nothing")
	s.conjure("water")
	await t.step(12)
	t.check(s.found("carter"), "water clears the carter at once (%.2f, %s, cam %.0f, %s, open %s)" % [s.covered("carter"), s.mode, s.cam, Drop._d().found, t.main.front.visible])
	s.hand = s.on_him("carter", s.WATCH) - Vector2(s.cam, 0)
	await t.step(8)
	await t.tap("interact")
	t.check(s.mode == "watch" and not Drop._d().watch, "you look at the watch")
	Pulse.w.t = PulseData.EVERY - .5
	await t.step(60)
	t.check(Drop._d().watch and Drop._d().ticks == 1, "and with the beat it goes on one second")
	await t.shot("drop-watch.png")
	await t.tap("ui_cancel")
	await t.step(10)
	# the drawing
	await t.tap("belt")
	await t.step(8)
	t.check(s.mode == "paper", "the drawing comes out")
	s.hand = s.on_him("yrsa", Vector2(320, 500)) - Vector2(s.cam, 0)
	await t.step(8)
	await t.tap("interact")
	t.check(s.mode == "paper", "on Yrsa it matches nothing")
	s.cam = 100.0
	s.hand = s.on_him("solveig", Vector2(340, 515)) - Vector2(s.cam, 0)
	await t.step(8)
	await t.shot("drop-paper.png")
	await t.tap("interact")
	await t.step(8)
	t.check(s.mode == "laid", "on Solveig it does")
	s.hand = s.on_him("solveig", s.FACE) - Vector2(s.cam, 0)
	await t.step(8)
	await t.tap("interact")
	t.check(Drop._d().paper == "have", "her face is as it was")
	s.hand = s.on_him("solveig", s.ARM) - Vector2(s.cam, 0)
	await t.step(8)
	await t.tap("interact")
	await t.step(8)
	t.check(Drop._d().paper == "known", "her hand isn't")
	await t.shot("drop-laid.png")
	await t.tap("ui_cancel")
	await t.step(10)
	t.check(s.mode == "" and t.main.front.visible, "first you put the paper away")
	await t.tap("ui_cancel")
	await t.step(10)
	t.check(not t.main.front.visible, "and then you step back")
	await _open(1080)
	t.check(t.main.front.scene.covered("solveig") < .5, "it stays as you left it (%.2f)" % t.main.front.scene.covered("solveig"))
	await t.tap("ui_cancel")
	await t.step(10)


func _fish() -> void:
	await _go("fish")
	Pulse.w.t = 1.0
	var e: Enemy = Drop.w.ent
	Drop.hit(e, "plant", "orb")
	t.check(Drop.w.cut == 0, "plants do nothing to it")
	Run.P.position = Drop.sq(DropData.FISH) + Vector2(0, -50)
	await t.step(6)
	t.check(Run.talk_to == "drop:strike", "you can break the ice by hand (%s)" % Run.talk_to)
	for i in 4:
		await t.tap("interact")
		await t.step(26)
	t.check(Drop.w.cut > .4, "and it opens (%.2f)" % Drop.w.cut)
	await t.shot("drop-fish.png")
	var was: float = Drop.w.cut
	Pulse.w.t = PulseData.EVERY - .05
	await t.step(10)
	t.check(Drop.w.cut < was, "the beat shuts it a little")
	Drop.hit(e, "fire", "orb")
	Drop.hit(e, "fire", "orb")
	await t.step(6)
	t.check(Drop.w.rock != null and Run.talk_to == "grip", "fire gets it out (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(4)
	t.check(Grip.carrying(), "in your arms")
	await t.shot("drop-arms.png")
	await t.tap("interact")
	await t.step(4)
	t.check(not Grip.carrying() and Drop._d().fish == "", "you can put it down")
	await t.tap("interact")
	Run.P.position = Drop.PAIL_AT() + Vector2(50, 0)
	await t.step(6)
	await t.tap("interact")
	await t.step(4)
	t.check(not Grip.carrying() and Drop._d().fish == "pail", "and in the bucket")
	Pulse.w.t = 0.0
	await t.step(3)
	Drop.w.wake = DropData.WAKES - .3
	await t.step(24)
	t.check(Drop._d().fish == "alive", "it splashes")
	await t.shot("drop-pail.png")


func _book() -> void:
	await _go("two")
	Drop._d().fish = "pail"
	t.check(Drop.notes().size() == 4 and Drop.notes()[0][1] and not Drop.notes()[3][1], "four notes, one still open")
	t.main.book.open_section("journal", "quests")
	t.main.book.go("quests", "drop")
	await t.step(60)
	await t.shot("drop-notes.png")


func _look() -> void:
	for q in [["first", "drop-first.png", [92, 57]], ["all", "drop-all.png", [92, 56]], ["dead", "drop-dead.png", [97.0, 69.4]]]:
		await _go(q[0])
		Run.P.position = Drop.sq(q[2])
		await t.step(50)
		await t.shot(q[1])
	await _go("three")
	Drop._d().merge({"state": "rung"}, true)
	Drop.w.rung = 0.0
	Run.P.position = Drop.sq([105.2, 60.4])
	await t.step(330)
	await t.shot("drop-bell.png")

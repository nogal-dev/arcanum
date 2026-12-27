extends "res://tests/beacon_play.gd"
## "The nest" played whole (v0.145) with the keys, once per ending: Hesper's story, the way up over the last bridge, Ivo (called by his name,
## the basket put down, hit while he holds her), his hand, and then the shackle, the anchor or Corin's crown, and what you tell Hesper.
## node tools/godot/test.mjs nest_play [loose nailed sold] [es]

const HOW := ["loose", "nailed", "sold"]


func _still() -> void: t.main.world.test_input = {}
func _alone() -> void:
	for e in Run.E.duplicate(): if not Nest.is_it(e) and e.trouble == "":
		Run.E.erase(e)
		e.queue_free()


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	for how in HOW: if args.has(how) or not HOW.any(func(h): return args.has(h)): await _entire(how)


func _paces(way: Array) -> void:
	for q in way:
		var at: Vector2 = Vector2(q[0], q[1]) * 48.0
		await _walk(at, func(): return Run.P.position.distance_to(at) < 34, 25)
		_alone()
	_still()


## Up to where it says that, and the button.
func _push(at: Vector2, what: String, by := 25.0) -> void:
	await _walk(at, func(): return Run.talk_to == what or Run.P.position.distance_to(at) < 10, by)
	_still()
	await t.step(2)
	t.check(Run.talk_to == what, "%s (%s, at %s)" % [what, Run.talk_to, Run.P.position / 48.0])
	await t.tap("interact")


func _grips(done: Callable, secs: float) -> void:
	Input.action_press("interact")
	Nest.use(Run.talk_to)
	for i in int(secs * 60):
		if done.call(): break
		await t.step(1)
	Input.action_release("interact")


const UP := [[65.4, 56.2], [62.6, 46.4], [60, 34], [60, 29.5]]
const DOWN := [[60, 29.5], [60, 34], [62.6, 46.4], [65.4, 56.2]]


func _entire(how: String) -> void:
	print("   -- ", how)
	await t.from_save("mid", "crag", Vector2(60, 40) * 48.0)
	Nest.rehearse(t.main.world, "hesper")
	Nest._d().seen = false
	await t.step(5)
	_alone()
	var began := Run.time
	await _push(Nest.sq([66.4, 58.0]), "calma:baskets")
	await _push(Nest.sq([67.4, 60.2]), "hesper")
	await _answer([NestWords.Q_BASKETS, NestWords.Q_GO, NestWords.Q_GO, NestWords.BYE])
	t.check(Nest._d().basket == "got", "his basket")
	await _paces(UP)
	await _walk(Nest.sq([60, 22]), func(): return Nest.w.e.aggro, 20)
	_still()
	t.check(Nest.w.e.aggro, "he sees you")
	# the fight: called once, the basket down, and then your magic, most of it while his hands are full
	var from := Run.time
	var P := Run.P
	while Nest.alive() and Run.time - from < 200:
		var e: Enemy = Nest.w.e
		P.hp = P.max      # (whether you could take it is not what this is about)
		if Run.talk_to in ["nest:call", "nest:put"]: await t.tap("interact")
		var u := e.position - P.position
		var to := u.normalized() if u.length() > 230 else -u.normalized() if u.length() < 150 else Vector2.ZERO
		t.main.world.test_input = {"move": to, "slots": [true, false, false, false] if Nest.w.look <= 0 else [false, false, false, false], "aim": e.position}
		await t.step(4)
		if Run.time - from > 25 and Nest.w.hold > 0: Combat.deal(e, e.max * .05, Color.WHITE, true)
	_still()
	print("   the fight: %.0f s; %s, %s, %s, hp %s" % [Run.time - from, Run.zone.id, Nest.w.e, Run.P.position / 48.0, Run.P.hp])
	t.check(Nest._d().called and Nest._d().basket == "left", "called, and the basket left")
	await t.step(30)
	t.check(Nest._d().ivo == "fell", "he falls")
	await _until(func(): return Run.fight <= 0, 600)
	var d := Nest._d()
	var body := Vector2(d.at[0], d.at[1])
	body += Nest.sq(NestData.CRACK).direction_to(body) * 46
	await _push(body, "nest:hand")
	await t.step(20)
	await _push(body, "nest:stones")
	if how != "sold":
		await _push(Nest.sq(NestData.CRACK) + Vector2(-20, 56), "nest:chain")
		await _answer([NestWords.C_LOOSE if how == "loose" else NestWords.C_NAIL])
		await t.step(10)
		if how == "loose": await _walk(Nest.sq(NestData.ANCHOR) + Vector2(-40, 62), func(): return Run.talk_to == "nest:shackle", 15)
		_still()
		await t.step(2)
		await _grips(func(): return Nest.chain() != "", 40)
		t.check(Nest.chain() == how, how)
	await _paces([[60, 23]] + DOWN)
	if how == "sold":
		await _push(Nest.sq(NestData.CORIN) + Vector2(20, 50), "corin")
		await _answer([NestWords.Q_CRACK, NestWords.Q_YES, NestWords.BYE])
		await _push(Nest.sq(NestData.SPOT) + Vector2(-20, 0), "nest:crown")
		await _paces([[73.7, 61.2]])
		await _until(func(): return Nest.chain() == "sold", 1500)
		t.check(Nest.chain() == "sold", "sold")
		await _answer([NestWords.BYE])
	else:
		await _push(Nest.sq(NestData.CORIN) + Vector2(20, 50), "corin")
		await _answer([NestWords.BYE] if how == "loose" else [NestWords.Q_EAT])
		await t.step(90)
	await _push(Nest.sq([67.4, 60.4]), "hesper", 50)
	await _answer([NestWords.Q_BEEN, NestWords.Q_LIE if how == "nailed" else NestWords.Q_TRUTH, NestWords.BYE])
	await t.step(60)
	t.check(Save.d.quests.nest.state == "done", "done, %.0f s in all" % (Run.time - began))
	t.check(Purse._d().paid.has("nest"), "and paid")
	if how == "nailed":
		await _push(Nest.sq([67.4, 60.4]), "hesper")
		await _answer([NestWords.Q_LATE, NestWords.BYE])
		t.check(Nest.told(), "late")

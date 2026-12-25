extends "res://tests/signe_play.gd"
## "One single stone" played whole (v0.121) with the keys, from the split sill to the new one: cut with Jory and his bucket (cut), found
## by knocking at both ends (found), and one of the Quiet Ones (quiet). Only the roads between the capital and the quarry are skipped.
## About a minute each: node tools/godot/test.mjs sill_play <cut | found | quiet> [es]

const HOWS := ["cut", "found", "quiet"]
const X = preload("res://data/sill_words.gd")
const D = preload("res://data/sill_data.gd")


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in HOWS)
	for part in HOWS:
		if not only.is_empty() and not only.has(part): continue
		print("   -- %s" % part)
		await _all(part)


func _all(how: String) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268))
	Sill.rehearse(t.main.world, "ask")
	await t.step(6)
	_ready_()
	await _use(D.SILL, "sill:look")
	await _use(Run.people.gate_sergeant.at, "gate_sergeant")
	await _answer([X.Q_WHAT, X.Q_TAKE, QuarryWords.Q_BYE])
	await t.step(10)
	t.check(Sill.state() == "asked", "you take it on")
	await _to("quarry", Sill.sq([101.0, 44.0]))
	await _use(Mates.by("thora").position, "thora")
	await _answer([X.Q_STONE, X.Q_WAYS, X.Q_HEAR, X.Q_THIRD, QuarryWords.Q_BYE])
	await t.step(10)
	t.check(Sill.looking(), "she tells you the three ways")
	# (they go to their places while you are elsewhere)
	await _to("hub", Vector2(1500, 1268))
	await call("_" + how)
	t.check(Sill.state() == "sent" and Sill.how() == how, "it is on its way: %s" % Sill.how())
	await _to("capgate", Vector2(620, 3216))
	await _use(Sill.sill_at(), "sill:look")
	await _use(Run.people.gate_sergeant.at, "gate_sergeant")
	await _answer([X.Q_PAY])
	await t.step(10)
	t.check(Sill.state() == "done" and Save.d.quests.sill.state == "done", "and paid")
	if how == "found":
		await _until(func(): return Run.people.carter.at.distance_to(D.RUSK) < 8, 900)
		await _use(D.RUSK, "carter")
		await _answer([X.Q_FOUND, QuarryWords.Q_BYE])
		t.check(Sill._d().rusk, "Rusk tells you")
	await _to("quarry", Sill.sq([101.0, 44.0]))
	for id in ["thora", "jory", "berit", "ansel", "roald", "merrin", "aila", "dunstan"]:
		var said := _hear(id)
		t.check(said.get("text", "") != "" and not said.options.is_empty(), "%s has something to say" % id)
		Run.dialog_next = {}


func _cut() -> void:
	await _to("quarry", Sill.sq(D.POSTS.jory) + Vector2(60, -70))
	await _use(Mates.by("jory").position, "jory")
	await _answer([X.Q_CUT])
	await t.step(10)
	t.check(Sill.cutting(), "nine wedges")
	safe = true
	var from := Run.time
	while Sill.cutting() and Run.time - from < 170:
		var b: Dictionary = Sill.live.bank
		P.hp = P.max
		# (whatever has come, they and you see to it: here only they do)
		if b.bucket == 0:
			if not await _walk(Sill.sq(D.BARREL), func(): return Run.talk_to == "sill:barrel" or not Sill.cutting(), 8): continue
		else:
			var i: int = b.wet.find(b.wet.min())
			await _walk(Sill.wedge(i) + Vector2(0, -36), func(): return Sill.near_wedge(P.position) == i and Run.talk_to == "sill:pour" or not Sill.cutting(), 5)
		if Run.talk_to.begins_with("sill:"): await t.tap("interact")
		await t.step(4)
	_log("%.0f s of wedges: %s" % [Run.time - from, Sill._d().cut])
	t.check(Sill._d().cut == "good", "it comes away whole, with nothing but a bucket")
	await t.step(60)
	_calm_()
	await t.step(60)
	await _use(Mates.by("jory").position, "jory")
	await _answer([X.Q_SEND])
	await t.step(10)


func _found() -> void:
	await _to("quarry", Sill.sq([72.0, 102.0]))
	var good := []
	for i in D.STONES.size():
		if not D.STONES[i][4] == "arch": continue
		var low := 1.0
		for x in [-1.6, 1.6]:
			var q: Array = D.STONES[i]
			var at := Sill.sq(q) + Vector2(x * T, 86 if i == 2 else -86).rotated(deg_to_rad(q[2]))
			await _walk(at, func(): return P.position.distance_to(at) < 22, 40)
			t.check(Run.talk_to == "sill:knock:%d" % i, "beside %d (%s)" % [q[3], Run.talk_to])
			await t.tap("interact")
			await t.step(20)
			low = minf(low, Sill.live.knock.get("r", 0.0))
		if low >= D.SINGS: good.append(i)
	t.check(good.size() == 1, "one sings at both ends: %s" % [good])
	await _use(Mates.by("merrin").position, "merrin")
	await _answer([Sill.tt(X.Q_NUMBER).format({"n": D.STONES[good[0]][3]}), X.Q_SURE, QuarryWords.Q_BYE])
	await t.step(10)
	t.check(Sill._d().good, "and it is the sound one")


func _quiet() -> void:
	await _to("quarry", Sill.sq([27.0, 30.0]))
	await _use(Mates.by("berit").position, "berit")
	await _answer([X.Q_BEST, X.Q_ASIDE, SigneWords.Q_SILENT, X.Q_SHOVE])
	await t.step(60)
	t.check(Sill._d().shoved, "you move them")
	await _walk(Sill.sq(D.QUIET), func(): return Run.talk_to == "sill:fell", 20)
	for i in 3:
		await t.tap("interact")
		await t.step(40)
	t.check(await _until(func(): return Sill.state() == "sent", 600), "it comes down")
	await t.step(120)
	_ready_()

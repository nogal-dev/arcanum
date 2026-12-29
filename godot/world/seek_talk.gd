class_name SeekTalk
## Who says what among those somebody is looking for (v0.179; the game is Seek's, the words SeekWords').

const W := preload("res://data/seek_words.gd")

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, s := "Farewell") -> Dictionary: return {"label": T(s), "fn": close}
static func _do(label: String, what: Callable, close: Callable) -> Dictionary: return {"label": T(label), "fn": func():
	what.call()
	close.call()}


static func talk(id: String, close: Callable, reopen: Callable) -> Dictionary:
	match id:
		"agda": return _agda(close, reopen)
		"fitch": return _fitch(close, reopen)
		"pair": return _pair(close)
		"osgood": return _osgood(close)
	return {}


static func _agda(close: Callable, reopen: Callable) -> Dictionary:
	var n: Dictionary = W.WHO.agda
	return Quests._say(n, T(W.A_MEET[Seek.times("agda") % 3]), [_do(W.Q_WAIT, Seek.wait_with, close), _do(W.Q_LAKE, Seek.scare, close),
		{"label": T(W.Q_COME), "fn": func(): AdventurerTalk._next(Quests._say(n, T(W.A_COME), [_do(W.Q_WAIT, Seek.wait_with, close), _bye(close, "Not now")]), reopen)}])


static func _fitch(close: Callable, reopen: Callable) -> Dictionary:
	var n: Dictionary = W.WHO.fitch
	var hide := func(): Seek._mine("fitch").plan = "hide"
	var own := func(how: bool) -> Array: return [_do(W.Q_GUILD, Seek.lead_fitch, close), _do(W.Q_HIDE, hide, close)] + ([{"label": T(W.Q_HOW), "fn": func(): AdventurerTalk._next(Quests._say(n, T(W.F_HOW), [_do(W.Q_GUILD, Seek.lead_fitch, close), _do(W.Q_HIDE, hide, close), _bye(close, "Not now")]), reopen)}] if how else [])
	return Quests._say(n, T(W.F_MEET[Seek.times("fitch") % 3]), own.call(true) + [_bye(close, "Not now")])


static func _pair(close: Callable) -> Dictionary:
	var n: Dictionary = W.WHO.pair
	if Seek.w.has("door"): return Quests._say(n, AdventurerTalk._pick(W.T_DOOR), [_bye(close, "Leave")])
	var m := Seek._mine("fitch")
	var again: bool = m.get("met", false)
	m.met = true
	var opts := []
	if m.get("found", false): opts.append(_do(W.Q_NO, func():
		Seek.w.pair[0].say(W.T_NO, true)
		Seek.two_go("hid"), close))
	if Purse.coins() >= SeekData.OWES: opts.append(_do(W.Q_PAY, func():
		if not Purse.spend(SeekData.OWES): return
		Seek.w.pair[0].say(W.T_PAY, true)
		Seek.two_go("paid"), close))
	return Quests._say(n, T(W.T_AGAIN if again else W.T_MEET), opts + [_bye(close, W.Q_LOOK)])


static func _osgood(close: Callable) -> Dictionary:
	var n: Dictionary = W.WHO.osgood
	if Seek.w.osgood.st == "stuck": return Quests._say(n, T(W.O_BOAT), [_bye(close)])
	var zone: String = Adventurers.where("osgood").zone
	var said := T(W.O_NO_MONKS if zone == "marsh" and Knell.own_boat() else W.O_MEET[zone])
	if Seek.times("osgood") == 2: said += " " + T(W.O_AGAIN)
	return Quests._say(n, said, [_do(W.Q_PLANT, Seek.thanks, close)])


## In the guild's hall (WorldData), while the two wait outside, or for good once somebody paid.
static func hall(n: Dictionary, close: Callable) -> Dictionary: return Quests._say(n, AdventurerTalk._pick(W.F_SWEEP if Adventurers._of("fitch", "") == "paid" else W.F_HALL), [_bye(close)])

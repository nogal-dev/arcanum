class_name ThawTalk
## What they say at Rimewater of who comes out first (v0.156). Words in ThawWords.

static func T(s: String) -> String: return TranslationServer.translate(s)


## One after another: [who says it, what, what you answer]; and at the end, what is left to answer.
static func _chain(list: Array, last: Array, reopen: Callable, i := 0) -> Dictionary:
	var q: Array = list[i]
	var opts := last
	if i < list.size() - 1: opts = [{"label": T(q[2] if q.size() > 2 else ThawWords.Q_ON), "fn": func():
		Run.dialog_next = _chain(list, last, reopen, i + 1)
		reopen.call()}]
	return Quests._say(Quests._npc(q[0]), T(q[1]), opts)


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Thaw.on(): return {}
	var W := ThawWords
	var bye := [{"label": T(W.BYE), "fn": close}]
	match Thaw.state():
		"":
			if not Thaw.calls() or not DropData.RALLY.has(id): return {}
			var how := [["ilse", W.I_HOW], ["ilse", W.I_HOW2], ["leif", W.I_WATER]]
			var ask := {"label": T(W.Q_HOW), "fn": func():
				Thaw._d().face = true
				Run.dialog_next = _chain(how, [{"label": T(W.Q_THINK), "fn": close}], reopen)
				reopen.call()}
			return _chain([["ilse", W.I_CALL_LATE if Drop.told() == "late" else W.I_CALL, W.Q_ON], ["ilse", W.I_FIRST], ["ilse", W.I_WHY], ["eskil", W.E_FIRST], ["leif", W.L_FIRST], ["anders", W.A_FIRST], ["ilse", W.I_YOU]],
				[{"label": T(W.Q_HOW), "fn": func():
					Thaw.meet()
					ask.fn.call()}], reopen)
		"met":
			if id == "ilse":
				Thaw._d().face = true
				return Quests._say(n, DropTalk._pick("thaw_ilse", W.I_WAIT), [{"label": T(W.Q_HOW), "fn": func():
					Run.dialog_next = _chain([["ilse", W.I_HOW], ["ilse", W.I_HOW2], ["leif", W.I_WATER]], bye, reopen)
					reopen.call()}] + bye)
			if W.OTHERS.has(id):
				if id == "sunniva": Thaw._d().wet = true
				return Quests._say(n, DropTalk._pick("thaw_" + id, W.OTHERS[id]), bye)
		"chosen": if ThawData.ROW.has(id) and Thaw.helps(id): return Quests._say(n, DropTalk._pick("thaw_busy", W.BUSY), bye)
		"out": if ThawData.ROUND.has(id): return Quests._say(n, "...", bye)
		"woken": if ThawData.ROUND.has(id) or id == Thaw.person(): return _woke(close, reopen)
		"done":
			var said: Dictionary = W.AFTER[Thaw.who()] if Thaw.end() == "alive" else W.AFTER_DEAD[Thaw.who()].merged(W.DEAD_ALL)
			if said.has(id): return Quests._say(n, DropTalk._pick("thaw_done_" + id, said[id]), bye)
	return {}


static func _woke(close: Callable, reopen: Callable) -> Dictionary:
	var W := ThawWords
	var id := Thaw.who()
	var fin := func():
		close.call()
		Thaw.finish()
	if Thaw.end() == "dead":
		var said: Array = {"solveig": [["ilse", W.D_ILSE, W.Q_SORRY], ["ilse", W.D_ILSE2]], "yrsa": [["eskil", W.D_ESKIL, W.Q_SORRY], ["eskil", W.D_ESKIL2]], "carter": [["leif", W.D_LEIF, W.Q_SORRY], ["anders", W.D_ANDERS]]}[id]
		return _chain(said, [{"label": T(W.Q_LEAVE), "fn": fin}], reopen)
	var take := [{"label": T(W.Q_TAKE).format({"xp": ThawData.XP}), "fn": fin}]
	var list: Array = {"solveig": [["solveig", W.S_1], ["ilse", W.S_I1], ["solveig", W.S_2], ["ilse", W.S_I2]], "yrsa": [["yrsa", W.Y_1], ["eskil", W.Y_E1], ["yrsa", W.Y_2], ["eskil", W.Y_E2]], "carter": [["hemming", W.C_1], ["anders", W.C_A1], ["hemming", W.C_2]]}[id]
	if Thaw._d().light < ThawData.LIGHT: list.insert(1, [Thaw.person(), W.HURT[id]])
	return _chain(list + [["leif", W.L_WALL], ["ilse", W.I_END_SOLVEIG if id == "solveig" else W.I_END]], take, reopen)

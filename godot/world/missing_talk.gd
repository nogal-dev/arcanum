class_name MissingTalk
## What they say at Rimewater of the one who is missing (v0.157). Words in MissingWords.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _then(q: String, f: Callable, reopen: Callable) -> Dictionary: return {"label": T(q), "fn": func():
	Run.dialog_next = f.call()
	reopen.call()}


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Missing.on(): return {}
	var W := MissingWords
	var d: Dictionary = Missing._d() if Missing._is() else {}
	var s := Missing.state()
	var bye := [{"label": T(W.BYE), "fn": close}]
	if s == "":
		if id == "leif" and Missing.calls(): return _leif(close, reopen)
		return Quests._say(n, DropTalk._pick("miss_s", W.S_NONE), bye) if id == "sunniva" and Missing.calls() else {}
	if s == "woken" and (MissingData.ROUND.has(id) or id == "torvald"): return _woke(close, reopen)
	if s == "done": return _after(id, n, d, close, reopen)
	match id:
		"leif":
			if s == "told": return Quests._say(n, DropTalk._pick("miss_l", W.L_WAIT), bye)
			if s in ["found", "race"]: return Quests._say(n, DropTalk._pick("miss_lf", W.L_FOUND), bye)
		"ragna":
			if s == "told": return Quests._say(n, DropTalk._pick("miss_r", W.R_COUNT), bye)
			if s == "found": return _ragna(n, d, close, reopen)
			if s in ["race", "push"] and d.how == "won": return Quests._say(n, DropTalk._pick("miss_rw", W.R_WAIT), bye)
		"sunniva":
			if s == "told": return Quests._say(n, DropTalk._pick("miss_s", W.S_NONE), bye)
			if s == "found" and not d.her: return Quests._say(n, T(W.S_1), [_then(W.Q_WAS, func():
				return Quests._say(n, T(W.S_2), [_then(W.Q_ON, func():
					Missing.tell_her()
					return Quests._say(n, T(W.S_3), bye), reopen)]), reopen)])
			if s == "found": return Quests._say(n, DropTalk._pick("miss_sw", W.S_WITH), bye)
			if s in ["race", "push"] and d.her: return Quests._say(n, DropTalk._pick("miss_sr", W.S_RUN), bye)
	if s in ["home", "out"] and MissingData.ROUND.has(id): return Quests._say(n, T(W.COME) if s == "home" else "...", bye)
	return {}


static func _leif(close: Callable, reopen: Callable) -> Dictionary:
	var W := MissingWords
	var go := {"label": T(W.Q_GO), "fn": func():
		close.call()
		Missing.begin("told")}
	return ThawTalk._chain([["leif", W.L_1 if Thaw.end() == "alive" else W.L_1_DEAD], ["leif", W.L_2], ["leif", W.L_3, W.Q_WHO], ["leif", W.L_WHO, W.Q_WHERE], ["leif", W.L_WHERE]], [go], reopen)


static func _ragna(n: Dictionary, d: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := MissingWords
	return ThawTalk._chain([["ragna", W.R_1, W.Q_CUT], ["ragna", W.R_2, W.Q_BELL], ["ragna", W.R_3, W.Q_ON]], _ways(n, d, W.R_3, close, reopen), reopen)


## What you can do with her. A dead one out of the ice proves her right; a fish that swims, or his daughter, doesn't.
static func _ways(n: Dictionary, d: Dictionary, said: String, close: Callable, reopen: Callable) -> Array:
	var W := MissingWords
	d.knew = true
	var run := [{"label": T(W.Q_RUN), "fn": close}]
	var win := func(white: String) -> Dictionary: return Quests._say(n, T(white), [_then(W.Q_ON, func():
		Missing.race("won")
		return Quests._say(n, T(W.R_HORN), run), reopen)])
	var out := []
	if Drop.on() and Drop._d().fish == "alive": out.append(_then(W.Q_FISH, func(): return win.call(W.R_WHITE), reopen))
	if Thaw.end() == "alive": out.append(_then(W.Q_SEEN[Thaw.who()], func(): return win.call(W.R_WHITE_SEEN), reopen))
	elif said != W.R_DEAD: out.append(_then(W.Q_ALIVE, func(): return Quests._say(n, T(W.R_DEAD), _ways(n, d, W.R_DEAD, close, reopen)), reopen))
	if d.her: out.append(_then(W.Q_HER, func(): return Quests._say(Quests._npc("sunniva"), T(W.S_HER), [_then(W.Q_ON, func(): return win.call(W.R_WHITE_HER), reopen)]), reopen))
	out.append(_then(W.Q_OUT, func():
		Missing.race("forced")
		return Quests._say(n, T(W.R_OUT), run), reopen))
	out.append(_then(W.Q_SHARE, func(): return Quests._say(n, T(W.R_SHARE), [{"label": T(W.Q_TAKE_IT), "fn": func():
		close.call()
		Missing.lose("sold")}, _then(W.Q_BACK, func(): return Quests._say(n, T(W.R_3), _ways(n, d, W.R_3, close, reopen)), reopen)]), reopen))
	return out


## Her two lads, out on the river.
static func sled(close: Callable, reopen: Callable) -> Dictionary:
	var W := MissingWords
	var d := Missing._d()
	var won: bool = d.how == "won"
	var n := {"id": "hauler1", "name": T("Ragna's lads"), "role": T("Ice haulers"), "c": "#a8c4d8"}
	var free := {"label": T(W.Q_SHORE if won else W.Q_RUN), "fn": func():
		close.call()
		Missing.unload()}
	var let := {"label": T(W.Q_PASS), "fn": func():
		close.call()
		Missing.lose("let")}
	var two := func() -> Dictionary: return Quests._say(n, T(W.H_2), [_then(W.Q_LEAVE_IT, func(): return Quests._say(n, T(W.H_HELP if won else W.H_GONE), [free]), reopen)])
	return Quests._say(n, T(W.H_1_STOP if won else W.H_1), [_then(W.Q_ALIVE, two, reopen)] + ([] if won else [let]))


static func _woke(close: Callable, reopen: Callable) -> Dictionary:
	var W := MissingWords
	var fin := func():
		close.call()
		Missing.finish()
	if Missing.end() == "dead": return ThawTalk._chain([["sunniva", W.D_1, W.Q_SORRY], ["sunniva", W.D_2], ["leif", W.D_L]], [{"label": T(W.Q_LEAVE), "fn": fin}], reopen)
	return ThawTalk._chain([["torvald", W.T_1], ["sunniva", W.S_A], ["torvald", W.T_2], ["sunniva", W.S_B], ["torvald", W.T_3], ["sunniva", W.S_C], ["leif", W.L_END]],
		[{"label": T(W.Q_TAKE).format({"xp": MissingData.XP}), "fn": fin}], reopen)


static func _after(id: String, n: Dictionary, d: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := MissingWords
	var bye := [{"label": T(W.BYE), "fn": close}]
	var end := Missing.end()
	if end in ["alive", "dead"]:
		var said: Dictionary = W.AFTER[end]
		if id == "ragna": return Quests._say(n, DropTalk._pick("miss_ra", W.R_AFTER), bye)
		if not said.has(id): return {}
		var lines: Array = said[id].duplicate()
		if id == "leif" and end == "alive" and Thaw.end() == "dead": lines[0] = W.L_AFTER_ONE
		return Quests._say(n, DropTalk._pick("miss_" + end + id, lines), bye)
	match id:
		"ragna": return Quests._say(n, DropTalk._pick("miss_rs", W.R_AFTER_SOLD if end == "sold" else W.R_AFTER_LET), bye)
		"sunniva":
			if d.said != "": return Quests._say(n, DropTalk._pick("miss_sa", W.S_AFTER[d.said]), bye)
			var say := func(what: String, text: String) -> Callable: return func():
				Missing.answer(what)
				return Quests._say(n, T(text), [{"label": T(W.Q_LEAVE), "fn": close}])
			return Quests._say(n, T(W.S_ASK), [_then(W.Q_LATE, say.call("late", W.S_LATE), reopen) if end == "late" else _then(W.Q_LET, say.call("let", W.S_LET), reopen), _then(W.Q_LIE, say.call("lie", W.S_LIE), reopen)])
		"leif": if d.said != "": return Quests._say(n, DropTalk._pick("miss_la", {"late": W.L_AFTER_LATE, "let": W.L_AFTER_LET, "lie": W.L_AFTER_LIE}[d.said]), bye)
	return {}

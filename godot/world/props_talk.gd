class_name PropsTalk
## What they say at Rimewater of the props, and of going up to the ledge (v0.165). Words in PropsWords.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _then(q: String, f: Callable, reopen: Callable) -> Dictionary: return {"label": T(q), "fn": func():
	Run.dialog_next = f.call()
	reopen.call()}


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Props.on(): return {}
	var W := PropsWords
	var s := Props.state()
	var bye := [{"label": T(W.BYE), "fn": close}]
	if s == "": return _leif(close, reopen) if id == "leif" and Props.calls() else {}
	# (if her father was taken away, first she asks you that)
	if id == "sunniva" and Missing.end() in ["sold", "let", "late"] and Missing._d().said == "": return {}
	if Props.gone_up(id) and id != "leif" or id == "leif" and s == "done" and Props.w.there.has("leif"):
		if not Props.w.there.has(id): return Quests._say(n, T(W.PACKING[0]), bye)
		return Quests._say(n, DropTalk._pick("prop_up_" + id, W.UP_THERE[id]), bye)
	var whole := Props.end() == "whole"
	match id:
		"leif":
			if s == "set": return _end(close, reopen)
			if s == "done": return Quests._say(n, DropTalk._pick("prop_ld", W.L_DONE if whole or Props.count() == 3 else W.L_DONE_PART), bye)
			var k := Props.count()
			var said := DropTalk._pick("prop_l", W.L_WAIT_CUT if Props.at_cut() else W.L_WAIT)
			if k == 0: return Quests._say(n, said, bye)
			return Quests._say(n, said, [_then(W.Q_ENOUGH, func(): return Quests._say(n, T(W.L_SURE[k - 1]), [_then(W.Q_SURE, func(): return _end(close, reopen), reopen), {"label": T(W.Q_NOT), "fn": close}]), reopen)] + bye)
		"ragna": return Quests._say(n, DropTalk._pick("prop_r", W.R_DONE if Props.stands("cut") else W.R_HELP), bye)
		"eskil":
			var no := W.E_NO_YRSA if Thaw.end() == "alive" and Thaw.who() == "yrsa" else W.E_NO
			return Quests._say(n, DropTalk._pick("prop_e", W.E_DONE), [_then(W.Q_UP_ESKIL, func(): return Quests._say(n, T(no), [_then(W.Q_BELL, func(): return Quests._say(n, T(W.E_BELL), bye), reopen), _then(W.Q_ESKIL, func(): return Quests._say(n, T(W.E_DONT), bye), reopen)]), reopen)] + bye)
	if not id in PropsData.ASKED: return {}
	var lines: Array = (W.BUSY if s == "told" and not Props.stands("street") else W.DONE if s != "done" or whole else W.DONE_PART)[id]
	var key := id + ("_" + _her() if id == "sunniva" else "")
	if id == "sunniva" and Missing.end() == "let": return Quests._say(n, DropTalk._pick("prop_" + id, lines), [_then(W.Q_UP, func():
		Props.stay(id)
		return Quests._say(n, T(W.S_LET), bye), reopen)] + bye)
	var ask := func() -> Dictionary: return Quests._say(n, T(W.ASK[key]), [_then(W.Q_NO[key], func():
		Props.stay(id)
		return Quests._say(n, T(W.STAYS[key]), bye), reopen), _then(W.Q_YES[key], func():
		Props.go_up(id)
		return Quests._say(n, T(W.GOES[key]), bye), reopen)])
	return Quests._say(n, DropTalk._pick("prop_%s_%s" % [s, id], lines), [_then(W.Q_UP, ask, reopen)] + bye)


## What she is waiting for down there, by how it went with her father.
static func _her() -> String:
	var e := Missing.end()
	return e if e in ["alive", "dead"] else "lie" if Missing._d().said == "lie" else "far"


static func _leif(close: Callable, reopen: Callable) -> Dictionary:
	var W := PropsWords
	return ThawTalk._chain([["leif", W.L_1], ["leif", W.L_2, W.Q_FRONT], ["leif", W.L_3, W.Q_TIMBER], ["leif", W.L_4, W.Q_BOARDS], ["leif", W.L_5], ["leif", W.L_6], ["leif", W.L_7]],
		[{"label": T(W.Q_GO), "fn": func():
			close.call()
			Props.begin()}], reopen)


static func _end(close: Callable, reopen: Callable) -> Dictionary:
	var W := PropsWords
	var k := Props.count()
	var up: String = W.L_UP_ALL if Props.all_up() else W.L_UP_NONE if Props._d().up.is_empty() else W.L_UP_SOME
	var list := [["leif", W.L_SET], ["leif", W.L_SET_2]] if k == 3 else [["leif", W.L_PART[str(k)]]]
	return ThawTalk._chain(list + [["leif", up], ["leif", W.L_PAY]], [{"label": T(W.Q_TAKE).format({"xp": PropsData.XP}), "fn": func():
		close.call()
		Props.finish()}], reopen)

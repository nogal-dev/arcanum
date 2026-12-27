class_name DropTalk
## What they say at Rimewater of the people in the ice (v0.155). Words in DropWords.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()
## One thing said, and what comes after it.
static func _then(q: String, f: Callable, reopen: Callable) -> Dictionary: return {"label": T(q), "fn": func(): _next(f.call(), reopen)}
static func _bye(close: Callable) -> Array: return [{"label": T(DropWords.BYE), "fn": close}]
static var _turn := {}
## Each time the next of them, so that nothing goes unheard.
static func _pick(id: String, list: Array) -> String:
	_turn[id] = int(_turn.get(id, -1)) + 1
	return T(list[_turn[id] % list.size()])


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Drop.on(): return {}
	if id == "ilse": return _ilse(n, close, reopen)
	if not DropWords.FOLK.has(id): return {}
	if Drop.state() in ["sure", "rung"] and id == "gro" or id == "gro" and Drop.told() == "": Drop._d().heard = true      # (the fish that jumped in the pan)
	var said: Dictionary = DropWords.FOLK[id]
	var key := id + Drop.told()
	return Quests._say(n, _pick(key, said[Drop.told()]), _bye(close))


static func _ilse(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := DropWords
	var d := Drop._d()
	match Drop.state():
		"": return Quests._say(n, T(W.CRY), [_then(W.Q_YES, func(): return Quests._say(n, T(W.I_FIRST), [_then(W.Q_ON, func(): return _asks(n, W.I_FIRST2, close, reopen), reopen)]), reopen)])
		"asked": return _reports(n, close, reopen, "")
		"sure": return Quests._say(n, T(W.I_RING if Drop.proofs().size() >= 3 else W.I_MORE), _bye(close))
		"rung":
			if Drop.w.rung < DropData.COMES: return Quests._say(n, "...", _bye(close))
			return Quests._say(n, T(W.I_TELL), [_then(W.Q_ALIVE, func(): return _alive(n, close, reopen), reopen), _then(W.Q_DEAD, func(): return _dead(n, close, reopen), reopen)])
	if not Drop.well_done() and not Run.trouble.is_empty(): return {}
	if d.told == "dead": return Quests._say(n, _pick("ilse_dead", W.I_AFTER.dead), [_then(W.Q_SORRY, func():
		return Quests._say(n, T(W.I_SORRY), [_then(W.Q_ON, func():
			Drop.own_up()
			return Quests._say(n, T(W.I_SORRY2), [{"label": T(W.Q_LEAVE), "fn": close}]), reopen)]), reopen)] + _bye(close))
	# (half the time, what she says of everything else)
	var turn: int = _turn.get("ilse_turn", 0)
	_turn.ilse_turn = turn + 1
	return Quests._say(n, _pick("ilse" + d.told, W.I_AFTER[d.told]), _bye(close)) if turn % 2 == 1 else {}


## What you can ask her before you look, each thing once.
static func _asks(n: Dictionary, text: String, close: Callable, reopen: Callable, done := []) -> Dictionary:
	var W := DropWords
	var list := []
	for q in [["who", W.Q_WHO, W.I_WHO], ["how", W.Q_HOW, W.I_HOW]]:
		if not done.has(q[0]): list.append(_then(q[1], func(): return _asks(n, q[2], close, reopen, done + [q[0]]), reopen))
	list.append({"label": T(W.Q_LOOK), "fn": func():
		close.call()
		if Drop.state() == "": Drop.begin()})
	return Quests._say(n, T(text), list)


## What you have found, each thing told once; with two, she is sure.
static func _reports(n: Dictionary, close: Callable, reopen: Callable, said: String) -> Dictionary:
	var W := DropWords
	var d := Drop._d()
	var opts := []
	if d.found.has("solveig") and d.paper == "": opts.append(_then(W.Q_SEEN, func():
		Drop.give_paper()
		return _reports(n, close, reopen, W.I_PAPER), reopen))
	for q in [["hand", W.Q_HAND, W.I_HAND], ["watch", W.Q_WATCH, W.I_WATCH], ["fish", W.Q_FISH, W.I_FISH]]:
		if Drop.proofs().has(q[0]) and not d.said.has(q[0]): opts.append(_then(q[1], func():
			d.said.append(q[0])
			Save.save()
			return _reports(n, close, reopen, q[2]), reopen))
	if d.said.size() >= 2 and opts.is_empty(): opts.append(_then(W.Q_ON, func():
		Drop.sure()
		return Quests._say(n, T(W.I_SURE), [{"label": T(W.Q_BELL), "fn": close}]), reopen))
	elif d.said.size() == 1 and opts.is_empty() and said != "" and said != W.I_PAPER: opts.append(_then(W.Q_ON, func(): return Quests._say(n, T(W.I_ONE), _bye(close)), reopen))
	else:
		if said == "" and d.said.is_empty(): opts.append(_then(W.Q_WHO, func(): return _reports(n, close, reopen, W.I_WHO), reopen))
		opts.append_array(_bye(close))
	return Quests._say(n, T(said) if said != "" else _pick("ilse_wait", W.I_WAIT), opts)


static func _alive(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := DropWords
	var eskil := Quests._npc("eskil")
	var gro := Quests._npc("gro")
	var all: bool = Drop.proofs().size() >= 3
	var take := {"label": T(W.Q_TAKE).format({"xp": DropData.XP}), "fn": func():
		close.call()
		Drop.tell(true)}
	var last := _then(W.Q_ON, func(): return Quests._say(n, T(W.I_END_ALL if all else W.I_END_SOME), [take]), reopen)
	var more := _then(W.Q_ON, func(): return Quests._say(eskil, T(W.E_TELL_ALL2), [last]), reopen)
	return Quests._say(eskil, T(W.E_TELL_ALL if all else W.E_TELL_SOME), [_then(W.Q_ON, func(): return Quests._say(gro, T(W.G_TELL_ALL if all else W.G_TELL_SOME), [more if all else last]), reopen)])


static func _dead(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := DropWords
	return Quests._say(n, T(W.I_END_DEAD), [_then(W.Q_ON, func(): return Quests._say(Quests._npc("eskil"), T(W.E_END_DEAD), [{"label": T(W.Q_LEAVE), "fn": func():
		close.call()
		Drop.tell(false)}]), reopen)])

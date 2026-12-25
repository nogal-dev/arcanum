class_name WitchTalk
## Who says what in "The one who freezes it" (v0.126). Words in WitchWords; where the quest is, in Witch.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := WitchWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()
static func _to(label: String, box: Callable, reopen: Callable) -> Dictionary: return {"label": T(label), "fn": func(): _next(box.call(), reopen)}


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Witch.on(): return {}
	match id:
		"witch:talk": return _ice(close, reopen)
		"halla": return _halla(n, close, reopen)
		"sanna": return _sanna(n, close, reopen)
		"wystan": return _wystan(n, close, reopen)
		"nessa": if Witch._d().cap == "taken": return _cap(n, close, reopen)
	return _after(id, n, close)


## What each says of it, now and then, once it is done.
static func _after(id: String, n: Dictionary, close: Callable) -> Dictionary:
	if Witch.state() != "done" or ReedNight.mode() != "" or Sinking.out(): return {}
	var lines: Array = WitchWords.A.get(id, {}).get(Witch._d().told, [])
	return Quests._say(n, T(lines[floori(Run.rand() * lines.size()) % lines.size()]), _bye(close)) if not lines.is_empty() and (id == "sanna" or Run.rand() < .75) else {}


static func _sanna(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := WitchWords
	var d := Witch._d()
	var pay := func(told: String) -> Array: return [{"label": T(W.Q_TAKE).format({"xp": WitchData.XP}), "fn": func():
		close.call()
		Witch.finish(told)}]
	# what there is to tell her, however it ended (and also if it had ended before she asked)
	var tell := func() -> Array:
		if d.end == "dead": return [_to(W.Q_DONE, func():
			if d.state == "": Witch.begin()
			return Quests._say(n, T(W.S_DONE), [{"label": T(W.Q_DINNER), "fn": func():
				close.call()
				Witch.dinner()}]), reopen)]
		var say := func(q: String, s: String, told: String) -> Dictionary: return _to(q, func():
			if d.state == "": Witch.begin()
			return Quests._say(n, T(s), pay.call(told)), reopen)
		return [say.call(W.Q_TRUTH, W.S_TRUTH, "truth"), say.call(W.Q_LIE, W.S_LIE, "lie")]
	if Witch.due():
		var will: Array = [{"label": T(W.Q_WILL), "fn": func():
			Witch.begin()
			_next(Quests._say(n, T(W.S_WILL), _bye(close)), reopen)}] if d.end == "" else tell.call()
		return Quests._say(n, T(W.S_CALL), [_to(W.Q_SURE, func(): return Quests._say(n, T(W.S_SURE), will + _bye(close, W.LATER)), reopen)] + will + _bye(close, W.LATER))
	match d.state:
		"asked": return Quests._say(n, T(W.S_GOING), _bye(close))
		"tell":
			if d.told == "wystan": return Quests._say(n, T(W.S_WYSTAN), pay.call("wystan"))
			if d.told != "dead": return Quests._say(n, T(W.S_BACK), tell.call() + _bye(close, W.LATER))
			var opts := [_to(W.Q_KNEW, func():
				Karma.word(WitchData.ZONE, "bad", 14)
				People.add("sanna", "witch_knew")
				return Quests._say(n, T(W.S_KNEW), pay.call("dead")), reopen)] if d.knew else [_to(W.Q_DIDNT, func(): return Quests._say(n, T(W.S_DIDNT), pay.call("dead")), reopen)]
			return Quests._say(n, T(W.S_FELL), opts + [_to(W.Q_SILENT, func(): return Quests._say(n, T(W.S_SILENT), pay.call("dead")), reopen)])
	return _after("sanna", n, close)


static func _wystan(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := WitchWords
	var d := Witch._d()
	if ReedNight.mode() != "" or Sinking.out(): return {}
	if d.wystan == "edge": return Quests._say(n, T(W.WY_KILLED if d.end == "dead" else W.WY_WAITS), _bye(close))
	if d.wystan in ["seen", "rowing"] and d.end == "":
		return Quests._say(n, T(W.WY_BACK), [{"label": T(W.Q_EDGE), "fn": func():
			d.wystan = "edge"
			Save.save()
			_next(Quests._say(n, T(W.WY_GO), _bye(close)), reopen)}] + _bye(close, W.LATER))
	if d.pipe and d.wystan == "" and d.end == "":
		var row := [{"label": T(W.Q_ROW), "fn": func():
			close.call()
			Witch.row()}] + _bye(close, W.LATER)
		return Quests._say(n, T(SinkingWords.WY_AFTER[0]), [_to(W.Q_PIPE, func(): return Quests._say(n, T(W.WY_PIPE), [_to(W.Q_HERS, func(): return Quests._say(n, T(W.WY_READ), row), reopen)]), reopen)] + _bye(close))
	# (the boat somebody hid comes before any small talk)
	return {} if ReedNight._d().lowen == "seen" else _after("wystan", n, close)


## On her ice, when she knows that you know.
static func _ice(close: Callable, reopen: Callable) -> Dictionary:
	var W := WitchWords
	var box := func(text: String, opts: Array) -> Dictionary: return {"name": T(W.WITCH), "role": T(W.ROLE), "c": "#7fc8e8", "portrait": "halla", "text": T(text), "options": opts}
	var go := func(trial: bool) -> Callable: return func():
		close.call()
		Witch.start(trial)
	return box.call(W.H_HELLO, [_to(W.Q_KNOW, func(): return box.call(W.H_KNOW, [{"label": T(W.Q_READY), "fn": go.call(true)}] + _bye(close, W.LATER)), reopen),
		_to(W.Q_GONE, func(): return box.call(W.H_GONE, [{"label": T(W.Q_READY), "fn": go.call(false)}] + _bye(close, W.LATER)), reopen)] + _bye(close, W.LATER))


static func _halla(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := WitchWords
	var d := Witch._d()
	if not d.get("name", false): return Quests._say(_nameless(n), T(W.H_PASS_HELD if d.get("held", false) else W.H_PASS), [_to(W.Q_NAME, func():
		d.name = true
		Artifacts.give("rope")
		for k in ["witch_waited", "witch_rope"]: People.add("halla", k)
		return Quests._say(n, T(W.H_NAME), _asks(n, close, reopen)), reopen)])
	if Witch.mode() == "after": return Quests._say(n, T(W.H_TELL), _asks(n, close, reopen))
	var said: String = W.H_HOME_LIE if d.told == "lie" and Run.rand() < .5 else W.H_HOME_WY if d.told == "wystan" and Run.rand() < .5 else W.H_HOME[floori(Run.rand() * 3) % (3 if d.told == "wystan" else 2)]
	return Quests._say(n, T(said), _asks(n, close, reopen))


static func _nameless(n: Dictionary) -> Dictionary:
	var out := n.duplicate()
	out.name = WitchWords.WITCH
	return out


## What you can ask her, as long as you like; and, on the ice, how it ends.
static func _asks(n: Dictionary, close: Callable, reopen: Callable) -> Array:
	var W := WitchWords
	var d := Witch._d()
	var out := []
	if not d.get("wall", false): out.append(_to(W.Q_WALL, func():
		d.wall = true
		People.add("halla", "witch_cave")
		return Quests._say(n, T(W.H_WALL), _asks(n, close, reopen)), reopen))
	if not d.get("from", false): out.append(_to(W.Q_FROM, func():
		d.from = true
		var had := Rumours.holds("chest:river")
		if not had: Rumours.learn("savings", "npc:halla")
		return Quests._say(n, T(W.H_FROM_HAD if had else W.H_FROM), _asks(n, close, reopen)), reopen))
	if Witch.mode() != "after": return out + _bye(close)
	var leave := func() -> void:
		close.call()
		Witch.go_home()
	if d.wystan != "edge": return out + [_to(W.Q_TELL, func(): return Quests._say(n, T(W.H_TELL), [{"label": T(W.BYE), "fn": leave}]), reopen)]
	var wy := Quests._npc("wystan")
	return out + [_to(W.Q_ON, func(): return Quests._say(wy, T(W.WY_CAP), [_to(W.Q_ON, func(): return Quests._say(n, T(W.H_CAP), [_to(W.Q_ON, func():
		People.add("wystan", "witch_cap")
		return Quests._say(wy, T(W.WY_TELL), [{"label": T(W.BYE), "fn": leave}]), reopen)]), reopen)]), reopen)]


static func _cap(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := WitchWords
	return Quests._say(n, T(ReedWords.A.nessa_alone), [_to(W.Q_CAP, func():
		Witch._d().cap = "given"
		People.add("nessa", "witch_boycap")
		Karma.shift(2)
		Save.save()
		return Quests._say(n, T(W.N_CAP), [_to(W.N_CAP_WHO, func(): return Quests._say(n, T(W.N_CAP_END), _bye(close)), reopen)]), reopen)] + _bye(close))

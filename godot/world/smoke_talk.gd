class_name SmokeTalk
## What Aldous says, under Vegahonda or on its roofs, and what they say at the farm of a letter that was never sent (v0.135). Words in SmokeWords.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable) -> Array: return [{"label": T(SmokeWords.BYE), "fn": close}]
static func _pick(list: Array) -> String: return T(list[floori(Run.rand() * list.size()) % list.size()])
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Smoke.on() or not id in ["aldous", "wenna", "bryn"]: return {}
	if Smoke.letter() == "mine" and not Smoke.w.kept.has(id) and _may(id): return _offer(id, n, close, reopen)
	if id == "aldous": return _aldous(n, close, reopen)
	if Smoke.letter() == id and _may(id) and Run.rand() < .4: return Quests._say(n, _pick(SmokeWords.W_AFTER if id == "wenna" else SmokeWords.R_AFTER), _bye(close))
	return {}


## Is there anything else between you just now? (Then the letter waits.)
static func _may(id: String) -> bool:
	if id == "aldous": return Smoke.state() != ""
	var field = Troubles.state("dryfield")
	return Flow.state() in ["", "done"] and not (field != null and field.get("razed", false)) and Run.trouble.is_empty() and (id != "wenna" or Flow.state() == "done")


static func _offer(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SmokeWords
	var show := {"label": T(W.Q_SHOW), "fn": func(): _next(_reads(id, n, close, reopen), reopen)}
	return Quests._say(n, T(W.GIVE_A if id == "aldous" else W.GIVE), [show, {"label": T(W.Q_NOT), "fn": func():
		Smoke.w.kept[id] = true
		_next(Quests.talk(id, close, reopen), reopen)}])


static func _reads(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SmokeWords
	Smoke.give(id)
	var bye := _bye(close)
	match id:
		"aldous":
			var arm := {"label": T(W.Q_ARM), "fn": func():
				close.call()
				Smoke.come_out()}
			return Quests._say(n, T(W.A_LETTER), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.A_LETTER2), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.A_LETTER3), [arm]), reopen)}]), reopen)}])
		"wenna": return Quests._say(n, T(W.W_LETTER), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.W_LETTER2), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.W_LETTER3), bye), reopen)}]), reopen)}])
	return Quests._say(n, T(W.R_LETTER), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.R_LETTER2), bye), reopen)}])


static func _aldous(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SmokeWords
	# (he was given the letter, and you went before helping him up)
	if Smoke.letter() == "aldous" and not Smoke.out(): return Quests._say(n, T(W.A_LETTER3), [{"label": T(W.Q_ARM), "fn": func():
		close.call()
		Smoke.come_out()}])
	match Smoke.state():
		"":
			var night := func() -> void: _next(Quests._say(n, T(W.A_NIGHT), [{"label": T(W.Q_ON), "fn": func(): _next(_asks(n, close, reopen, []), reopen)}]), reopen)
			return Quests._say(n, T(W.A_FIRST), [{"label": T(W.Q_DOOR), "fn": night}, {"label": T(W.Q_SMOKE), "fn": func(): _next(Quests._say(n, T(W.A_SMOKE), [{"label": T(W.Q_DOOR), "fn": night}]), reopen)}])
		"asked": return Quests._say(n, _pick(W.A_WAIT), _bye(close))
		"read":
			var takes := {"label": T(W.Q_WAGES).format({"xp": SmokeData.XP}), "fn": func():
				close.call()
				Smoke.finish()}
			var wages := {"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.A_WAGES), [takes]), reopen)}
			var last := func() -> void: _next(Quests._say(n, T(W.A_DRAIN2), [{"label": T(W.Q_KNOW), "fn": func(): _next(Quests._say(n, T(W.A_KNOW), [wages]), reopen)}, wages]), reopen)
			var coming := func() -> void: _next(Quests._say(n, T(W.A_COMING), [{"label": T(W.Q_ON), "fn": last}]), reopen)
			var wrong := func():
				Smoke.again()
				_next(Quests._say(n, T(W.A_WRONG), _bye(close)), reopen)
			return Quests._say(n, T(W.A_HOW), [{"label": T(W.Q_ONE), "fn": func(): _next(Quests._say(n, T(W.A_ONE), [{"label": T(W.Q_ON), "fn": coming}]), reopen)},
				{"label": T(W.Q_TWO), "fn": wrong}, {"label": T(W.Q_THREE), "fn": wrong}])
	if Smoke.out(): return Quests._say(n, _pick(W.A_OUT), _bye(close))
	var news := Rumours.line_from("aldous")
	if news != "": return Quests._say(n, T(news), _bye(close))
	if Smoke._d().seen.has("table") and not Smoke._d().face:
		Smoke._d().face = true
		return Quests._say(n, T(W.A_TABLE), _bye(close))
	return Quests._say(n, _pick(W.A_AFTER), _bye(close))


## What you can ask him, each thing once, and what he asks of you.
static func _asks(n: Dictionary, close: Callable, reopen: Callable, done: Array, said := SmokeWords.A_ASK) -> Dictionary:
	var W := SmokeWords
	var list := []
	for q in [["noise", W.Q_NOISE, W.A_NOISE], ["drain", W.Q_DRAIN, W.A_DRAIN], ["why", W.Q_WHY, W.A_WHY]]:
		if not done.has(q[0]): list.append({"label": T(q[1]), "fn": func(): _next(_asks(n, close, reopen, done + [q[0]], q[2]), reopen)})
	list.append({"label": T(W.Q_DO), "fn": func():
		var go := {"label": T(W.Q_COUNT), "fn": func():
			close.call()
			Smoke.begin()}
		var edge := {"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.A_EDGE), [go]), reopen)}
		_next(Quests._say(n, T(W.A_DO), [go if Flow.over() else edge]), reopen)})
	return Quests._say(n, T(said), list)

class_name CampTalk
## Who says what among the ash gatherers (v0.134): Tansy, who gives the orders, old Odger, who listens to the spouts, and Joss, with the
## goats. Words in HerdWords and SpoutWords; what happens, in Herd and Spout.

const FOLK := ["tansy", "odger", "joss"]

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := HerdWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _pick(list: Array) -> String: return T(list[floori(Run.rand() * list.size()) % list.size()])
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not id in FOLK or not Herd.on(): return {}
	match id:
		"tansy": return _tansy(n, close, reopen)
		"odger": return _odger(n, close, reopen)
	return _joss(n, close)


static func _news(id: String, n: Dictionary, close: Callable, list: Array) -> Dictionary:
	var news := Rumours.line_from(id)
	return Quests._say(n, T(news) if news != "" else _pick(list), _bye(close))


static func _tansy(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := HerdWords
	match Herd.state():
		"":
			var go := {"label": T(W.Q_GO), "fn": func():
				Herd._d().state = "asked"
				People.add("tansy", "herd")
				Commission.start(HerdData.QUEST)
				close.call()}
			var ash := {"label": T(W.Q_ASH), "fn": func(): _next(Quests._say(n, T(W.T_ASH), [go]), reopen)}
			return Quests._say(n, T(W.T_ASK), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.T_ASK2), [go, ash]), reopen)}])
		"back":
			var e := Herd.end()
			var takes := {"label": T(W.Q_SILENT if e == "joss" else W.Q_TAKE).format({"xp": HerdData.XP}), "fn": func():
				close.call()
				Herd.thanks()}
			return Quests._say(n, T(W.T_BACK[e]).format({"n": Herd.missing()}), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.T_BACK2[e]), [takes]), reopen)}])
		"done": return _news("tansy", n, close, W.T_AFTER[Herd.end()])
	return Quests._say(n, _pick(W.T_WAIT), _bye(close))


static func _joss(n: Dictionary, close: Callable) -> Dictionary:
	var W := HerdWords
	if Herd.state() == "back": return Quests._say(n, T(W.J_BACK[Herd.end()]), _bye(close))
	if Herd.state() == "done": return _news("joss", n, close, W.J_AFTER[Herd.end()])
	if Herd._joss_on(): return Quests._say(n, _pick(W.J_ROCK), _bye(close))
	var only: bool = not Herd.w.goats.any(func(g): return g.st == "rock" and g.i != HerdData.OLD)
	return Quests._say(n, T(W.J_OUT if only else W.J_OUT2), [{"label": T(W.Q_BACK), "fn": close}, {"label": T(W.Q_LEAVE), "fn": func():
		close.call()
		Herd.finish()}])


static func _odger(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SpoutWords
	var d := Spout._d()
	match d.state:
		"":
			var yes := {"label": T(W.Q_DO), "fn": func():
				Spout.ask()
				close.call()}
			var how := {"label": T(W.Q_HOW), "fn": func(): _next(Quests._say(n, T(W.O_HOW), [yes]), reopen)}
			return Quests._say(n, T(W.O_FIRST), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.O_ASK), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.O_ASK2), [how, yes]), reopen)}]), reopen)}])
		"asked":
			var k := Spout.capped()
			if k == 0: return Quests._say(n, T(W.O_NONE), [{"label": T(W.Q_HOW), "fn": func(): _next(Quests._say(n, T(W.O_HOW), _bye(close)), reopen)}] + _bye(close))
			if k < 3: return Quests._say(n, _pick(W.O_BACK).format({"n": k}), _bye(close))
			var pick := func() -> void:
				d.told = true
				_next(Quests._say(n, T(W.O_THREE2), [{"label": T(W.Q_LEAVE), "fn": func():
					close.call()
					Spout.finish("whistle")}, {"label": T(W.Q_THINK), "fn": func():
					Save.save()
					close.call()}]), reopen)
			return Quests._say(n, T(W.O_THREE), [{"label": T(W.Q_ON), "fn": pick}])
	return _news("odger", n, close, (W.O_HOT if Spout.end() == "hot" else W.O_WHISTLE) + HerdWords.O_BESS)

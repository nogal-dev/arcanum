class_name SinkingTalk
## Who says what on "The sinking road" (v0.123). Words in SinkingWords; where the quest is, in Sinking.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _one(l: Array) -> String: return T(l[floori(Run.rand() * l.size()) % l.size()])
static func _bye(close: Callable, label := SinkingWords.Q_BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(n: Dictionary, text: String, options: Array, reopen: Callable) -> void:
	Run.dialog_next = Quests._say(n, text, options)
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Sinking.on(): return {}
	var d := Sinking._d()
	if id == "corbin":
		# he has seen what you do for a cart, and says so where it counts
		if d.state != "" or not Sinking.helped() or d.corbin or not Troubles.talk(id).is_empty(): return {}
		d.corbin = true
		return Quests._say(n, T(SinkingWords.CORBIN), _bye(close))
	if not id in ["sanna", "wystan", "abel", "tilde", "marl", "perkin"]: return {}
	if Karma.hostile(SinkingData.ZONE) and not Sinking.out() and d.state != "tell": return Quests._say(n, T(SinkingWords.HOSTILE), _bye(close), T(Sinking.called(n)))
	if id == "sanna": return _sanna(n, close, reopen)
	if Sinking.out(): return _road(id, n, close, reopen)
	var W := SinkingWords
	var news := Rumours.line_from(id) if d.state == "done" else ""
	if news != "": return Quests._say(n, T(news), _bye(close))
	if d.state in ["tell", "done"]:
		var how: String = "dead" if not d.perkin else d.salt
		match id:
			"wystan": return Quests._say(n, _one(W.WY_AFTER), _bye(close))
			# (if the white ones were left for last, you never saw the flashes)
			"abel": return Quests._say(n, _one(W.A_AFTER) if d.last != "pale" else T(W.A_SAW), _bye(close))
			"tilde": return Quests._say(n, T(W.T_AFTER[how]), _bye(close))
			"marl": return Quests._say(n, T(W.M_AFTER[how]), _bye(close))
		return Quests._say(n, T(W.P_AFTER[how]), _bye(close))
	var asked: bool = d.state == "asked"
	match id:
		"wystan": return Quests._say(n, T(W.WY_SAW if asked else W.WY_BEFORE), _bye(close))
		"abel": return Quests._say(n, T(W.A_SAW), _bye(close))
		"marl": return Quests._say(n, T(W.M_SAW if asked else W.M_BEFORE), _bye(close))
		"perkin": return Quests._say(n, T(W.P_SAW if asked else W.P_BEFORE), _bye(close))
	if not asked: return Quests._say(n, T(W.T_BEFORE), _bye(close))
	return Quests._say(n, T(W.T_READY), [{"label": T(W.Q_GO), "fn": func():
		close.call()
		Sinking.begin()}] + _bye(close, W.Q_NOT_YET))


static func _sanna(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SinkingWords
	var d := Sinking._d()
	var who := T(Sinking.called(n))
	if d.state == "asked": return Quests._say(n, T(W.S_SEND if Sinking.out() else W.S_AGAIN if d.tries > 0 else W.S_GO), _bye(close))
	if d.state == "tell": return _told(n, close, reopen)
	if d.state == "done": return Quests._say(n, _one(W.S_AFTER), _bye(close))
	var take := [{"label": T(W.Q_DO), "fn": func():
		d.state = "asked"
		Commission.start(SinkingData.QUEST)
		_next(n, T(W.S_GO), _bye(close), reopen)}] + _bye(close, W.Q_LATER)
	var ask := [{"label": T(W.Q_ASK), "fn": func():
		Run.dialog_next = Quests._say(n, T(W.S_ASK), take, who)
		reopen.call()}] + _bye(close, W.Q_LATER)
	return Quests._say(n, T(W.S_OPEN if Sinking.helped() else W.S_DOOR), [{"label": T(W.Q_WHAT), "fn": func():
		Run.dialog_next = Quests._say(n, T(W.S_WHY), ask, who)
		reopen.call()}] + _bye(close), who)


static func _road(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SinkingWords
	var home := [{"label": T(W.Q_HOME), "fn": func():
		Sinking.over()
		close.call()}]
	match Sinking.phase():
		"yellow": return Quests._say(n, T(W.T_YELLOW), [{"label": T(W.Q_WHERE), "fn": func(): _next(n, T(W.T_REEDS), home, reopen)}])
		"blue": return Quests._say(n, T(W.T_BLUE if id == "tilde" else W.M_BLUE), home if id == "tilde" else _bye(close))
		"pale": return Quests._say(n, T(W.T_SEARCH), _bye(close, "On my way"))
		"back":
			var on := [{"label": T(W.Q_ON), "fn": func():
				close.call()
				Sinking.go_on()}]
			if not Sinking.w.road.get("dead", false): return Quests._say(n, T(W.T_BACK), on)
			return Quests._say(n, T(W.T_DEAD), [{"label": T(W.Q_DEAD), "fn": func(): _next(n, T(W.T_DEAD2), on, reopen)}])
	return Quests._say(n, T(W.T_END), [{"label": T(W.Q_TELL), "fn": func():
		Sinking.over()
		close.call()}])


## What you found, and what she makes of it.
static func _told(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SinkingWords
	var d := Sinking._d()
	var how: String = {"men": W.R_MEN, "sea": W.R_SEA}.get(d.salt, W.R_SHIP if d.perkin else W.R_SHIP_DEAD)
	var xp: int = Quests.def(SinkingData.QUEST).xp
	var pay := [{"label": T(W.Q_TAKE).format({"xp": xp}), "fn": func():
		d.state = "done"
		Save.d.quests[SinkingData.QUEST].state = "done"
		Save.d.pinned = Save.d.pinned.filter(func(x): return x != SinkingData.QUEST)
		Rules.gain_char_xp(xp)
		Run.toast(T("Reward: +{xp} experience.").format({"xp": xp}), Color("#ffd76a"))
		Save.save()
		close.call()}]
	var names := func(said: String, note: String) -> void:
		d.said = note
		People.add("sanna", "sinking_" + note)
		_next(n, T(said) + " " + T(W.S_PAY), pay, reopen)
	var blue := [{"label": T(W.Q_DUNNO), "fn": func(): names.call(W.S_DUNNO, "dunno")}]
	if d.ice: blue.push_front({"label": T(W.Q_ICE), "fn": func(): names.call(W.S_ICE, "ice")})
	if d.melted: blue.push_front({"label": T(W.Q_MELT), "fn": func(): names.call(W.S_MELT, "melt")})
	return Quests._say(n, T(how) + " " + T(W.R_ASK), [{"label": T(W.Q_MEN), "fn": func(): _next(n, T(W.S_MEN), blue, reopen)}])

class_name ReedTalk
## Who says what in "The night in the reeds" (v0.124). Words in ReedWords; where the quest is, in ReedNight.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := ReedWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not ReedNight.on(): return {}
	if id == "reeds:chief": return _chief(close, reopen)
	match id:
		"sanna": return _sanna(n, close, reopen)
		"wystan": return _wystan(n, close, reopen)
	var d := ReedNight._d()
	var A: Dictionary = ReedWords.A
	var said := ""
	match id:
		"tilde":
			if ReedNight.due() and not Sinking._d().marl: said = ReedWords.T_MARL
			elif d.state in ["tell", "done"]: said = {"safe": A.tilde_marl, "gone": A.tilde_gone, "burnt": A.tilde_burnt}.get(d.marl_is, A.tilde if d.state == "done" else "")
		"marl":
			if ReedNight.lost("tilde"): said = A.marl_alone
			elif d.marl_is == "safe": said = A.marl
		"perkin": if d.state == "done": said = A.perkin if Sinking._d().last == "pale" else A.perkin_once
		"abel": if d.flash and d.state in ["tell", "done"]: said = A.abel[0]
		"nessa": said = A.nessa if Sinking._d().perkin and not ReedNight.lost("perkin") else A.nessa_alone
		"gil": said = A.gil
	return Quests._say(n, T(said), _bye(close)) if said != "" else {}


static func _sanna(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := ReedWords
	var d := ReedNight._d()
	if ReedNight.due():
		var go := [{"label": T(W.Q_DARK), "fn": func():
			close.call()
			ReedNight.dusk()}] + _bye(close, W.LATER)
		var yes := {"label": T(W.Q_GO), "fn": func(): _next(Quests._say(n, T(W.S_GO), go), reopen)}
		var why := {"label": T(W.Q_WHY), "fn": func(): _next(Quests._say(n, T(W.S_WHY), [yes] + _bye(close, W.LATER)), reopen)}
		return Quests._say(n, T(W.S_CALL if Sinking._d().marl else W.S_CALL_MARL), [why, yes] + _bye(close, W.LATER))
	if d.state == "done": return Quests._say(n, T(W.A.sanna[floori(Run.rand() * 2) % 2]), _bye(close))
	if d.state != "tell" or ReedNight.mode() != "": return {}
	var fates := [d.gil, d.marl_is]
	var gone := fates.count("gone")
	var how: String = "burnt" if fates.has("burnt") else "lost_both" if gone > 1 else "lost" if gone > 0 else d.end
	var sad: bool = gone > 0 or fates.has("burnt")
	var out := func() -> void: _next(Quests._say(n, T(W.S_LANTERNS_SAD if sad else W.S_LANTERNS), [{"label": T(W.Q_OUT), "fn": func():
		close.call()
		ReedNight.evening()}] + _bye(close, W.LATER)), reopen)
	var opts := []
	if d.boxes or d.flash: opts.append({"label": T(W.Q_TOWER), "fn": func():
		People.add("sanna", "reeds_tower")
		_next(Quests._say(n, T(W.S_TOWER), [{"label": T(W.Q_ON), "fn": out}]), reopen)})
	opts.append({"label": T(W.Q_ON), "fn": out})
	return Quests._say(n, T(W.R[how]), opts)


static func _wystan(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := ReedWords
	var d := ReedNight._d()
	if ReedNight.mode() == "night": return _by_the_boat(n, close, reopen)
	if ReedNight.mode() == "eve": return _the_pile(n, close, reopen) if ReedNight.w.ph == "after" else {}
	if d.lowen == "seen":
		var keep := _bye(close, W.Q_KEEP)
		var cut := [{"label": T(W.Q_CUT), "fn": func():
			d.lowen = "told"
			People.add("wystan", "lowen_told")
			Save.save()
			_next(Quests._say(n, T(W.WY_CUT), _bye(close)), reopen)}] + keep
		return Quests._say(n, T(W.A.wystan[0]) if d.state == "done" else T(SinkingWords.WY_BEFORE if d.state == "" and Sinking.state() == "" else SinkingWords.WY_AFTER[0]), [{"label": T(W.Q_LOWEN), "fn": func(): _next(Quests._say(n, T(W.WY_LOWEN), cut), reopen)}] + keep)
	if d.lowen == "told" and Run.rand() < .5: return Quests._say(n, T(W.WY_TOLD), _bye(close))
	return Quests._say(n, T(W.A.wystan[floori(Run.rand() * 2) % 2]), _bye(close)) if d.state == "done" else {}


static func _by_the_boat(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := ReedWords
	if ReedNight.chased(): return Quests._say(n, T(W.W_BUSY), _bye(close))
	var safe := ReedNight.still("safe").size()
	var all: int = ReedNight.w.who.size()
	if ReedNight.settled():
		var burnt := not ReedNight.still("burnt").is_empty()
		var said: String = W.W_FIRE if burnt else W.W_NONE if safe == 0 else W.W_LESS if safe < all else W.W_FIRE_OUT if not Reeds.fire.is_empty() else W.W_BACK if all > 1 else W.W_BACK_ONE
		return Quests._say(n, T(said), [{"label": T(W.Q_HOME), "fn": func():
			close.call()
			ReedNight.dawn()}] + _bye(close, W.LATER))
	var leave := {"label": T(W.Q_LEAVE), "fn": func(): _next(Quests._say(n, T(W.W_LEAVE), [{"label": T(W.Q_HOME), "fn": func():
		close.call()
		ReedNight.dawn()}] + _bye(close, W.LATER)), reopen)}
	var ok := {"label": T(W.Q_OK), "fn": func(): _next(Quests._say(n, T(W.W_WAIT), _bye(close)), reopen)}
	if safe > 0: return Quests._say(n, T(W.W_SOME), [ok, leave])
	if ReedNight.w.has("told"): return Quests._say(n, T(W.W_WAIT), _bye(close) + [leave])
	ReedNight.w.told = true
	return Quests._say(n, T(W.W_START), [{"label": T(W.Q_BARGE), "fn": func(): _next(Quests._say(n, T(W.W_BARGE), [ok]), reopen)}, ok])


static func _the_pile(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := ReedWords
	var d := ReedNight._d()
	var end := func() -> void: _next(Quests._say(Quests._npc("sanna"), T(W.S_END if d.drowned.is_empty() else W.S_END_DEAD), [{"label": T(W.Q_TAKE).format({"xp": ReedData.XP}), "fn": func():
		close.call()
		ReedNight.finish()}]), reopen)
	var then := [{"label": T(W.Q_ON), "fn": end}]
	var opts := [{"label": T(W.Q_HELD), "fn": func(): _next(Quests._say(n, T(W.W_HELD), then), reopen)}]
	if d.plate: opts.append({"label": T(W.Q_SAW), "fn": func():
		People.add("wystan", "reeds_plate")
		_next(Quests._say(n, T(W.W_SAW), then), reopen)})
	opts.append({"label": T(W.Q_QUIET), "fn": end})
	return Quests._say(n, T(W.W_PILE), opts)


## The chief, if they like you: one of them, and you are even.
static func _chief(close: Callable, reopen: Callable) -> Dictionary:
	var W := ReedWords
	var e: Enemy = null
	for o in Run.E: if o.camp == ReedData.CAMP and o.role == "chief" and ReedNight.standing(o): e = o
	if e == null:
		close.call()
		return {}
	var box := func(text: String, opts: Array) -> Dictionary: return {"name": e.shown_name(), "role": T("Outlaw"), "c": e.def.c, "portrait": e.def.person, "text": T(text), "options": opts}
	if ReedNight.w.has("given"): return box.call(W.C_DONE, _bye(close))
	var tied: Array = ReedNight.still("tied")
	if tied.is_empty(): return box.call(W.C_DONE, _bye(close))
	var give := func(id: String) -> void:
		close.call()
		ReedNight.give(id)
	var ask := {"label": T(W.Q_GIVE), "fn": func():
		if tied.size() < 2: _next(box.call(W.C_GIVE_ONE, [{"label": T(W.Q_TAKE_HIM), "fn": give.bind(tied[0].id)}] + _bye(close, W.LATER)), reopen)
		else: _next(box.call(W.C_GIVE, [{"label": T(W.Q_GIL), "fn": give.bind("gil")}, {"label": T(W.Q_MARL), "fn": give.bind("marl")}] + _bye(close, W.LATER)), reopen)}
	return box.call(W.C_HELLO if tied.size() > 1 else W.C_HELLO_ONE, [{"label": T(W.Q_WHO), "fn": func(): _next(box.call(W.C_WHO, [ask] + _bye(close)), reopen)}, ask] + _bye(close))

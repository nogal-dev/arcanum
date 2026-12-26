class_name KnellTalk
## Who says what in "The drowned bell" (v0.128). Words in KnellWords; where the quest is, in Knell.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := KnellWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()
static func _to(label: String, box: Callable, reopen: Callable) -> Dictionary: return {"label": T(label), "fn": func(): _next(box.call(), reopen)}


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Knell.on(): return {}
	match id:
		"cuthbert": return _cuthbert(n, close, reopen)
		"bede": return _bede(n, close, reopen)
		"odell": return _odell(n, close, reopen)
		"knell:wystan": return _alongside(close, reopen)
		"wystan":
			var said := _wystan(n, close, reopen)
			if not said.is_empty(): return said
	return _after(id, n, close)


static func _after(id: String, n: Dictionary, close: Callable) -> Dictionary:
	if Knell.state() != "done" or ReedNight.mode() != "" or Beacon.mode() != "" or Witch.state() in ["asked", "tell"]: return {}
	var lines: Array = KnellWords.A["village" if Knell.end() == "village" else "theirs"].get(id, [])
	return Quests._say(n, T(lines[0]), _bye(close)) if not lines.is_empty() and Run.rand() < .4 else {}


# ---------------------------------------------------------------- the monks

static func _cuthbert(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := KnellWords
	var d := Knell._d()
	if d.state in ["tell", "done"] and d.end == "village": return Quests._say(n, T(W.C_LOST), _bye(close))
	if d.state == "done": return Quests._say(n, T(W.C_HOME[floori(Run.rand() * 3) % 3]), _met(n, close, reopen) + _bye(close))
	if d.state == "tell":
		var take := {"label": T(W.Q_TAKE).format({"xp": KnellData.XP}), "fn": func():
			close.call()
			Knell.finish()}
		var gives := func() -> Dictionary: return Quests._say(n, T(W.C_GIVE), [take])
		if d.truth: return Quests._say(n, T(W.C_THANKS_KNOWN), [_to(W.Q_ON, gives, reopen)])
		return Quests._say(n, T(W.C_THANKS), [_to(W.Q_ON, func():
			d.truth = true
			People.add("cuthbert", "knell_window")
			return Quests._say(n, T(W.C_TELLS), [_to(W.Q_ON, gives, reopen)]), reopen)])
	var asks := _window(n, W.C_WINDOW, close, reopen) + _met(n, close, reopen)
	if d.state == "asked":
		if Knell.dry(): return Quests._say(n, T(W.C_DRY), [_cart(W.Q_CART, "hermitage", close)] + asks + _bye(close, W.LATER))
		# (you had come across it before you met him)
		if d.get("found", false) and not d.has("told"):
			d.told = true
			People.add("cuthbert", "knell")
			return Quests._say(n, T(W.C_FOUND), [_to(W.Q_HOW, func(): return Quests._say(n, T(W.C_HOW), _bye(close, W.Q_DO)), reopen)] + asks + _bye(close))
		return Quests._say(n, T(W.C_STILL), asks + _bye(close))
	var will := {"label": T(W.Q_DO), "fn": func():
		Knell.begin("cuthbert")
		_next(Quests._say(n, T(W.C_GO), _bye(close)), reopen)}
	if Knell.dry(): return Quests._say(n, T(W.C_CALL), [_to(W.Q_DRY, func():
		Knell.begin("cuthbert")
		return Quests._say(n, T(W.C_DRY), [_cart(W.Q_CART, "hermitage", close)] + _bye(close, W.LATER)), reopen)] + asks + _bye(close))
	return Quests._say(n, T(W.C_CALL), [_to(W.Q_HOW, func(): return Quests._say(n, T(W.C_HOW), [will] + _bye(close, W.LATER)), reopen)] + asks + _bye(close))


static func _cart(label: String, where: String, close: Callable) -> Dictionary: return {"label": T(label), "fn": func():
	close.call()
	Knell.deliver(where)}


## The window: each has his own answer, and only one of them tells you.
static func _window(n: Dictionary, line: String, close: Callable, reopen: Callable) -> Array:
	var W := KnellWords
	if Knell._d().truth: return [_to(W.Q_KNOW, func():
		People.add("cuthbert", "knell_window")
		return Quests._say(n, T(W.C_KNOW), _bye(close)), reopen)] if n.id == "cuthbert" else []
	return [_to(W.Q_WINDOW, func(): return Quests._say(n, T(line), _bye(close)), reopen)]


static func _met(n: Dictionary, close: Callable, reopen: Callable) -> Array:
	return [_to(KnellWords.Q_MET, func(): return Quests._say(n, T(KnellWords.C_MET), _bye(close)), reopen)] if Knell.dry() and Knell._d().truth else []


static func _bede(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := KnellWords
	if Knell.end() != "": return Quests._say(n, T(W.B_HOME if Knell.end() == "hermitage" else W.B_LOST), _bye(close))
	return Quests._say(n, T(W.B_ASKED if Knell.state() == "asked" and not Knell.dry() else W.B_IDLE), _window(n, W.B_WINDOW, close, reopen) + _bye(close))


static func _odell(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := KnellWords
	if Knell.end() == "hermitage": return Quests._say(n, T(W.O_HOME), _bye(close))
	var d := Knell._d()
	var tells := [] if d.truth else [_to(W.Q_WINDOW, func(): return Quests._say(n, T(W.O_WINDOW), [_to(W.Q_WENT, func():
		d.truth = true
		People.add("odell", "knell_truth")
		Save.save()
		return Quests._say(n, T(W.O_WENT), _bye(close)), reopen)]), reopen)]
	return Quests._say(n, T(W.O_LOST if Knell.end() == "village" else W.O_IDLE), tells + _bye(close))


# ---------------------------------------------------------------- Wystan

static func _alongside(close: Callable, reopen: Callable) -> Dictionary:
	var W := KnellWords
	var n := Quests._npc("wystan")
	var off := func():
		Knell.wystan_leaves()
		close.call()
	return Quests._say(n, T(W.W_STOP), [_to(W.Q_ASKED, func(): return Quests._say(n, T(W.W_WHY), [_to(W.Q_SEE, func():
		Knell.wystan_leaves()
		People.add("wystan", "knell_asks")
		return Quests._say(n, T(W.W_SEE), [{"label": T(W.Q_ON), "fn": off}]).merged({"portrait": "wystan"}), reopen)]).merged({"portrait": "wystan"}), reopen)]).merged({"portrait": "wystan"})


static func _wystan(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := KnellWords
	var d := Knell._d()
	if ReedNight.mode() != "" or Beacon.mode() != "": return {}
	if d.state == "asked" and Knell.dry(): return Quests._say(n, T(W.W_DRY), [_cart(W.Q_CART_VILLAGE, "village", close)] + _bye(close, W.LATER))
	if d.state == "tell" and d.end == "village": return Quests._say(n, T(W.W_THANKS), [_to(W.Q_ON, func(): return Quests._say(n, T(W.W_BOAT), [{"label": T(W.Q_BOAT).format({"xp": KnellData.XP}), "fn": func():
		close.call()
		Knell.finish()}]), reopen)])
	if d.state == "done" and d.end == "hermitage" and not d.has("said"):
		d.said = true
		return Quests._say(n, T(W.W_THEIRS), _bye(close))
	return {}

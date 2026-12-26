class_name PorterTalk
## What Aldous says of his Guardian and of the wheel, and what the others say once the river has gone out (v0.138). Words in PorterWords.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable) -> Array: return [{"label": T(PorterWords.BYE), "fn": close}]
static func _pick(list: Array) -> String: return T(list[floori(Run.rand() * list.size()) % list.size()])
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()
static func _then(label: String, box: Callable, reopen: Callable) -> Dictionary: return {"label": T(label), "fn": func(): _next(box.call(), reopen)}


static var _asking := false
static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if _asking or not id in SpillTalk.FOLK or not (Porter.above() or id == "aldous" and Smoke.on()): return {}
	if id == "aldous": return _aldous(n, close, reopen)
	if not Porter.cold() or Spill.state() == "tell" or Herd.state() == "back" and id == "tansy": return {}
	if Smoke.letter() == "mine" and not Smoke.w.kept.has(id) and id in ["wenna", "bryn"]: return {}
	var heard: Array = Porter._d().heard
	var lines: Array = PorterWords.AFTER[id]
	if not heard.has(id):
		heard.append(id)
		return Quests._say(n, T(lines[0]), _bye(close))
	return Quests._say(n, _pick(lines), _bye(close)) if Run.rand() < .4 else {}


static func _aldous(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := PorterWords
	var d := Porter._d()
	# (the letter comes first, and nobody who sold them out is spoken to)
	if Spill.deal() or Smoke.letter() == "mine" and not Smoke.w.kept.has("aldous") or Smoke.letter() == "aldous" and not Smoke.out(): return {}
	if not Spill.over():
		return Quests._say(n, T(W.A_HINT), _bye(close)) if Smoke.out() and Porter.how() == "" and Run.rand() < .25 else {}
	if Spill.state() == "tell": return {}
	var out := Smoke.out()
	var why := {"label": T(W.Q_WHY), "fn": func(): _next(Quests._say(n, T(W.A_WHY), [_then(W.Q_ON, func(): return _wheel(n, close), reopen)]), reopen)}
	match d.state:
		"":
			_asking = true
			var box: Dictionary = Quests.talk("aldous", close, reopen)
			_asking = false
			if box.is_empty() or box.options.size() > 3: return box
			box.options.insert(box.options.size() - 1, _then(W.Q_FORGE, func(): return _forge(n, close, reopen), reopen))
			return box
		"done": return Quests._say(n, _pick(W.A_DONE_OUT if out else W.A_DONE_IN), _bye(close))
	if d.shut:
		var takes := {"label": T(W.Q_TAKE).format({"xp": PorterData.XP}), "fn": func():
			close.call()
			Porter.finish()}
		return Quests._say(n, T(W.A_SHUT_OUT if out else W.A_SHUT_IN), [_then(W.Q_ON, func(): return Quests._say(n, T(W.A_SHUT2), [takes]), reopen)])
	if d.how == "": return Quests._say(n, _pick(W.A_WAIT_HIM if out else W.A_WAIT_PIECE), _bye(close))
	if not Porter.w.get("kneel", {}).is_empty(): return {}
	if Porter.wants_piece() and d.piece == "": return Quests._say(n, _pick(W.A_WAIT_PIECE), _bye(close))
	if d.piece == "got":
		return Quests._say(n, T(SmokeWords.A_AFTER[0]), [_then(W.Q_PIECE, func():
			d.piece = "given"
			People.add("aldous", "wheel_piece")
			Save.save()
			return Quests._say(n, T(W.A_PIECE), [_then(W.Q_ON, func(): return Quests._say(n, T(W.A_PIECE2), [why]), reopen)]), reopen)])
	if d.tried and not Porter.drained():
		if d.dig == "on": return Quests._say(n, _pick(W.A_DIG_WAIT), _bye(close))
		var tell := {"label": T(W.Q_DIG), "fn": func():
			close.call()
			Porter.dig()}
		return Quests._say(n, T(W.A_BLOCKED_OUT if out else W.A_BLOCKED_IN), [_then(W.Q_ON, func(): return Quests._say(n, T(W.A_DIG), [tell]), reopen)])
	if not d.told: return Quests._say(n, T(W.C_AFTER), [why, _then(W.Q_ON, func(): return _wheel(n, close), reopen)])
	return Quests._say(n, _pick(W.A_WAIT), _bye(close))


static func _wheel(n: Dictionary, close: Callable) -> Dictionary:
	Porter._d().told = true
	return Quests._say(n, T(PorterWords.A_WHEEL), [{"label": T(PorterWords.Q_GO), "fn": close}])


static func _forge(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := PorterWords
	if Porter.how() != "" and Smoke.out():
		Porter.begin()
		return Quests._say(n, T(W.A_FORGE_BROKEN), [_then(W.Q_WHY, func(): return Quests._say(n, T(W.A_WHY), [_then(W.Q_ON, func(): return _wheel(n, close), reopen)]), reopen)])
	var go := {"label": T(W.Q_COME if Smoke.out() else W.Q_GO), "fn": func():
		close.call()
		Porter.begin()}
	return Quests._say(n, T(W.A_FORGE_OUT if Smoke.out() else W.A_FORGE_IN), [_then(W.Q_ON, func(): return Quests._say(n, T(W.A_FORGE_OUT2 if Smoke.out() else W.A_FORGE_IN2), [go]), reopen)])

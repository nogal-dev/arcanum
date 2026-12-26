class_name SpillTalk
## Who says what round the great night (v0.137): Aldous, who knows when; Bryn, the day before; and all of them, the morning after and from then on.
## Words in SpillWords; what happens, in Spill.

const FOLK := ["wenna", "wat", "nell", "bess", "bryn", "tansy", "joss", "odger", "aldous"]

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := SpillWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not id in FOLK or not (Spill.on() or id == "aldous" and Smoke.on()): return {}
	if Spill.over(): return _after(id, n, close, reopen)
	if id == "bryn": return _bryn(n, close, reopen)
	return _aldous(n, close, reopen) if id == "aldous" else {}


# ---------------------------------------------------------------- the day before

## What he would say anyway, and one more thing you can tell him.
static var _asking := false
static func _aldous(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if _asking or not Spill.offered(): return {}
	_asking = true
	var box: Dictionary = Quests.talk("aldous", close, reopen)
	_asking = false
	# (his own things first: the letter, the arm, coming down to them)
	if box.is_empty() or Smoke.letter() == "mine" and not Smoke.w.kept.has("aldous") or Smoke.letter() == "aldous" and not Smoke.out(): return box
	var W := SpillWords
	box.options.insert(box.options.size() - 1, {"label": T(W.Q_TIME), "fn": func():
		if Spill.half(): _next(Quests._say(n, T(W.A_HALF), _bye(close)), reopen)
		else: _next(Quests._say(n, T(W.A_TIME), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.A_TIME2), [{"label": T(W.A_NEITHER), "fn": func(): _next(_neither(n, close), reopen)}, _go(W.Q_TONIGHT, "house", close), {"label": T(W.Q_NOT), "fn": close}]), reopen)}]), reopen)})
	return box


static func _go(label: String, how: String, close: Callable) -> Dictionary: return {"label": T(label), "fn": func():
	close.call()
	Spill.start(how)}


static func _neither(n: Dictionary, close: Callable) -> Dictionary:
	var W := SpillWords
	var not_yet := {"label": T(W.Q_NOT), "fn": close}
	if Spill.can_drain(): return Quests._say(n, T(W.A_YES), [_go(W.Q_DRAIN, "drain", close), _go(W.Q_EACH, "house", close), not_yet])
	return Quests._say(n, T(W.A_NO), [_go(W.Q_TONIGHT, "house", close), not_yet])


static func _bryn(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SpillWords
	if Spill.bryn() == "yes" and Spill.offered(): return Quests._say(n, T(W.R_WAITS), _bye(close))
	if not Spill.bryn_waits(): return {}
	var d := Spill._d()
	var yes := {"label": T(W.Q_YES), "fn": func():
		d.bryn = "yes"
		People.add("bryn", "spill_yes")
		Save.save()
		_next(Quests._say(n, T(W.R_YES), _bye(close)), reopen)}
	var no := {"label": T(W.Q_NO), "fn": func():
		d.bryn = "no"
		People.add("bryn", "spill_no")
		Save.save()
		_next(Quests._say(n, T(W.R_NO), _bye(close)), reopen)}
	var opts := [yes, no]
	if Smoke.letter() == "mine": opts.push_front({"label": T(W.Q_LETTER), "fn": func():
		Smoke.give("bryn")
		d.bryn = "letter"
		Save.save()
		_next(Quests._say(n, T(SmokeWords.R_LETTER), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.R_BAR), _bye(close)), reopen)}]), reopen)})
	return Quests._say(n, T(W.R_FIRST), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.R_ASK), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.R_WARN), opts), reopen)}]), reopen)}])


# ---------------------------------------------------------------- the morning after, and from then on

static func _after(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SpillWords
	var d := Spill._d()
	# (what was left between you before it comes first)
	if Smoke.letter() == "mine" and Smoke.on() and not Smoke.w.kept.has(id) and id in ["wenna", "bryn", "aldous"] and SmokeTalk._may(id): return {}
	if id == "tansy" and Herd.state() == "back" or id in ["wenna", "tansy"] and Favour.state() == "tell" or id == "wenna" and not Flow.state() in ["", "done"]: return {}
	if d.state == "tell":
		if d.deal and id == "bryn": return _pays(n, close, reopen)
		if not d.deal and id == Spill.elder(): return _stake(id, n, close, reopen)
	var lines: Array = []
	var said: Dictionary = Spill.w.said if Spill.on() else {}
	match Spill.end():
		"drain":
			if Spill.w.get("ph", "") != "morn" and Run.rand() < .55: return {}
			lines = W.M_DRAIN[id] if id != "bryn" or d.bryn == "letter" else W.R_SHY
			if not d.dead.is_empty() and id == Spill.elder(): lines = [T(W.M_DEAD).format({"name": T(Quests._npc(d.dead[0]).name)})] + lines.slice(1)
		"camp":
			if d.deal:
				lines = (W.M_GONE_WOKE if d.whistled and W.M_GONE_WOKE.has(id) else W.M_GONE).get(id, [])
				if id == "bess": lines = [W.BESS_WHISTLES]
				if id == "aldous" and Favour.met(): lines = [W.A_NEVER]
				elif id == "aldous": lines = W.M_CAMP.aldous
				if id == "wenna" and Favour.together() and Favour.met(): lines = [W.M_GONE_FRIENDS] + lines
			else:
				lines = W.M_CAMP[id]
				if id == "bryn" and d.bryn == "yes": lines = [W.M_CAMP_DEAL] + lines
		"farm": lines = W.M_FARM[id]
	lines = lines.filter(func(s): return not "{n}" in s or d.saved.size() > 1)
	# (they didn't hear it from you)
	if d.saved.is_empty() and not d.deal: lines = W.M_LATE.get(id, []) + lines.filter(func(s): return not s in W.THANKFUL)
	if lines.is_empty(): return {}
	var i := int(said.get(id, 0))
	said[id] = i + 1
	return Quests._say(n, T(lines[i % lines.size()]).format({"n": d.saved.size()}), _bye(close))


static func _stake(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SpillWords
	var d := Spill._d()
	var takes := {"label": T(W.Q_TAKE).format({"xp": SpillData.XP}), "fn": func():
		close.call()
		Spill.finish()}
	var first: String = W.M_DRAIN.wenna[0] if d.dead.is_empty() else T(W.M_DEAD).format({"name": T(Quests._npc(d.dead[0]).name)})
	return Quests._say(n, T(first), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.M_DRAIN.wenna[1] if id == "wenna" else W.STAKE_ELSE), [takes]), reopen)}])


static func _pays(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SpillWords
	var takes := {"label": T(W.Q_IRON), "fn": func():
		close.call()
		Spill.finish()}
	var keep := {"label": T(W.Q_KEEP), "fn": func():
		Spill.finish(false)
		_next(Quests._say(n, T(W.R_KEEP), _bye(close)), reopen)}
	var opts := [takes, keep]
	if Spill.dead("odger"): opts.push_front({"label": T(W.Q_ODGER), "fn": func(): _next(Quests._say(n, T(W.R_ODGER), [takes, keep]), reopen)})
	return Quests._say(n, T(W.R_PAY), opts)

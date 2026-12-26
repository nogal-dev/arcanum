class_name FavourTalk
## Who says what in the two favours (v0.136): Wenna and Tansy ask, and are asked by the other's side; Aldous comes down; and what they all say
## afterwards. Words in FavourWords; what happens, in Favour.

const FARM := ["wenna", "wat", "nell", "bess", "bryn"]
const CAMP := ["tansy", "joss", "odger"]

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := FavourWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _pick(list: Array) -> String: return T(list[floori(Run.rand() * list.size()) % list.size()])
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if id == "aldous" and Run.zone != null and Run.zone.id == SmokeData.BELOW: return _aldous(n, close, reopen)      # (down there)
	if not Favour.on() or not (id in FARM or id in CAMP or id == "aldous"): return {}
	var W := FavourWords
	if Favour.razed() and id in FARM: return {}
	if Favour.mode() == "work": return Quests._say(n, _pick(W.ROUND[id]), _bye(close))
	if Favour.mode() == "gather": return Quests._say(n, _pick(W.MET.get(id, W.ROUND[id])), _bye(close))
	# (a letter in your pocket comes first)
	if Smoke.letter() == "mine" and not Smoke.w.kept.has(id) and id in ["wenna", "bryn", "aldous"]: return {}
	if id == "aldous": return _aldous(n, close, reopen)
	if Favour.cold() and id in FARM: return Quests._say(n, _pick(W.COLD[id]), _bye(close))
	var side := "farm" if id in FARM else "camp"
	var own := "wall" if side == "farm" else "pasture"
	if id in ["wenna", "tansy"]:
		if side == "farm" and not Flow.state() in ["", "done"] or side == "camp" and Herd.state() == "back": return {}
		if Favour.state() == "tell" and Favour.pick() == own: return _thanks(n, close)
		if Favour.offers(own) and not Favour.w.kept.has(id): return _asks(own, n, close, reopen, id)
		if Favour.state() == "do": return _waits(n, close, reopen) if Favour.pick() == own else _asked(side, n, close, reopen)
	if Favour.state() != "done" and not Favour.together(): return {}
	if Run.rand() < .3: return {}
	if Favour.met() and W.MET.has(id) and Run.rand() < .4: return Quests._say(n, _pick(W.MET[id]), _bye(close))
	var list: Array = W.TOGETHER.get(id, []) if Favour.together() else W.AFTER[Favour.how()].get(id, []) if Favour.pick() == own else W.WITHOUT.get(id, [])
	return {} if list.is_empty() else Quests._say(n, _pick(list), _bye(close))


static func _asks(what: String, n: Dictionary, close: Callable, reopen: Callable, id: String) -> Dictionary:
	var W := FavourWords
	var wall := what == "wall"
	var yes := {"label": T(W.Q_WALL if wall else W.Q_PASTURE), "fn": func():
		close.call()
		Favour.take(what)}
	var no := {"label": T(W.Q_NOT), "fn": func():
		Favour.w.kept[id] = true
		close.call()}
	var how := {"label": T(W.Q_HOW), "fn": func(): _next(Quests._say(n, T(W.WALL_HOW if wall else W.PASTURE_HOW), [yes, no]), reopen)}
	return Quests._say(n, T(W.WALL_ASK if wall else W.PASTURE_ASK), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.WALL_ASK2 if wall else W.PASTURE_ASK2), [how, yes, no]), reopen)}])


static func _waits(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := FavourWords
	if Favour.pick() == "wall": return Quests._say(n, _pick(W.WALL_WAIT), _bye(close))
	var go := {"label": T(W.Q_GO), "fn": func():
		close.call()
		Favour.start_night()}
	return Quests._say(n, _pick(W.PASTURE_WAIT), [{"label": T(W.Q_NIGHT), "fn": func(): _next(Quests._say(n, T(W.T_NIGHT), [go, {"label": T(W.Q_NOT), "fn": close}]), reopen)}] + _bye(close))


## You come from the others.
static func _asked(side: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := FavourWords
	var camp := side == "camp"
	var come := [{"label": T(W.Q_COME), "fn": func():
		close.call()
		Favour.start_work()}, {"label": T(W.Q_NOT), "fn": func():
		Favour._d().agreed = true
		close.call()}]
	if Favour._d().agreed: return Quests._say(n, T(W.AGAIN), come)
	var first: String = W.ASK_WALL if camp else W.ASK_HAY_LETTER if Smoke.letter() == "wenna" else W.ASK_HAY
	var second: String = W.ASK_WALL2 if camp else W.ASK_HAY2
	var ask := func() -> void:
		if not Favour.trusts(side): return _next(Quests._say(n, T(W.WHO[side]), _bye(close)), reopen)
		if first == W.ASK_HAY_LETTER: return _next(Quests._say(n, T(first), come), reopen)
		_next(Quests._say(n, T(first), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(second), come), reopen)}]), reopen)
	return Quests._say(n, _pick(W.WITHOUT["tansy" if camp else "wenna"]), [{"label": T(W.Q_ASK_WALL if camp else W.Q_ASK_HAY), "fn": ask}] + _bye(close))


static func _thanks(n: Dictionary, close: Callable) -> Dictionary:
	var W := FavourWords
	var s: String = {"magic": W.DONE_MAGIC, "hand": W.DONE_HAND, "washed": W.DONE_WASHED, "night": W.DONE_CAUGHT if Favour._d().caught else W.DONE_NIGHT, "together": W.DONE_TOGETHER}[Favour.how()]
	return Quests._say(n, T(s), [{"label": T(W.Q_TAKE).format({"xp": FavourData.XP}), "fn": func():
		close.call()
		Favour.finish()}])


## Where he has already said it this time: after that he goes on with his own things.
static var _been = null


static func _aldous(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := FavourWords
	var go := {"label": T(W.Q_COME), "fn": func():
		close.call()
		Favour.start_meeting()}
	if Favour.met(): return Quests._say(n, _pick(W.MET.aldous), _bye(close)) if Run.rand() < .6 else {}
	if Smoke.state() != "done" and not Smoke.out(): return {}
	if _been == Run.zone: return {}
	var base: String = ""
	if Favour.together(): base = W.A_OUT if Smoke.out() else W.A_WON
	elif Smoke.out() and Flow.state() == "done" and Herd.state() == "done": base = W.A_QUARREL[0] if Favour._d().met == "quarrel" else W.A_NOT
	if base == "": return {}
	if base == W.A_QUARREL[0]: return Quests._say(n, T(base), _bye(close))
	return Quests._say(n, T(SmokeWords.A_OUT[0] if Smoke.out() else SmokeWords.A_AFTER[0]), [{"label": T(W.Q_DOWN), "fn": func(): _next(Quests._say(n, T(base), [go, {"label": T(W.Q_NOT), "fn": close}]), reopen)}, {"label": T(W.BYE), "fn": func():
		_been = Run.zone
		close.call()}])

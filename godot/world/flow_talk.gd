class_name FlowTalk
## Who says what in "The flow" (v0.133). Words in FlowWords; where the quest is, in Flow.

const FAMILY := ["wenna", "wat", "nell", "bess", "bryn"]

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := FlowWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _pick(list: Array) -> String: return T(list[floori(Run.rand() * list.size()) % list.size()])
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Flow.on() or not id in FAMILY: return {}
	var W := FlowWords
	var d := Flow._d()
	var field = Troubles.state("dryfield")
	# (ruin her field, and nobody there has anything to say to you)
	if field != null and field.get("razed", false): return {} if id == "wenna" else Quests._say(n, T(W.RAZED[["wat", "nell", "bess", "bryn"].find(id) % 3]), _bye(close))
	match d.state:
		"runs": return Quests._say(n, T(W.HOUSE[id][0] if W.HOUSE.has(id) else W.CALL), _bye(close))
		"cool":
			if id != "wenna": return Quests._say(n, T({"wat": W.T_EVE, "bess": W.B_EVE, "bryn": W.R_EVE, "nell": W.N_EVE.hives if d.end == "hives" else W.N_EVE[""]}[id]), _bye(close))
			if d.asked: return Quests._say(n, T(W.W_WAIT), _bye(close))
			return Quests._say(n, T(W.W_EVE[d.end]), [{"label": T(W.Q_ON), "fn": func(): _next(Quests._say(n, T(W.W_FLOOR if Flow.lost("shed") else W.W_BED), [{"label": T(W.Q_SLEEP), "fn": func():
				d.asked = true
				Save.save()
				close.call()}]), reopen)}])
		"stakes":
			if id == "wenna": return _stakes(n, field, close, reopen)
	if id == "wenna" and (d.state != "done" or Run.rand() < .5): return {}
	if d.state in ["dry", "stakes", "done"] and d.end in ["shed", "hives"] and W.AFTER_LOST.has(id) and Run.rand() < .5: return Quests._say(n, _pick(W.AFTER_LOST[id]) if d.end == "hives" else T(W.AFTER_LOST[id][0]), _bye(close))
	# news worth going to look at comes before small talk
	var news := Rumours.line_from(id)
	return Quests._say(n, T(news) if news != "" else _pick(W.AFTER[id]), _bye(close))


static func _stakes(n: Dictionary, field, close: Callable, reopen: Callable) -> Dictionary:
	var W := FlowWords
	var takes := {"label": T(W.Q_THANKS).format({"xp": FlowData.XP}), "fn": func():
		close.call()
		Flow.finish()}
	var second := func() -> void: _next(Quests._say(n, T(W.W_STAKES2), [{"label": T(W.Q_WHAT), "fn": func(): _next(Quests._say(n, T(W.W_WHAT), [takes]), reopen)}, takes]), reopen)
	return Quests._say(n, T(W.W_STAKES.lost if field != null and field.state == "lost" else W.W_STAKES.done), [{"label": T(W.Q_ON), "fn": second}])

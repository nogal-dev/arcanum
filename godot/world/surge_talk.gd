class_name SurgeTalk
## Who says what after "The great tide" (v0.129). Words in SurgeWords; where the quest is, in Surge.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := SurgeWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()
static func _to(label: String, box: Callable, reopen: Callable) -> Dictionary: return {"label": T(label), "fn": func(): _next(box.call(), reopen)}


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Surge.on(): return {}
	match id:
		"surge:halla": return _inside(close, reopen)
		"sanna": if Surge.state() == "tell" or Surge.owed(): return _sanna(n, close, reopen)
		"wystan":
			var d := Surge._d()
			if d.state in ["tell", "done"] and d.halla != "dead" and not d.has("wy"):
				d.wy = true
				if d.halla == "saved": return Quests._say(n, T(SurgeWords.W_SAVED), [_to(SurgeWords.Q_ON, func(): return Quests._say(n, T(SurgeWords.W_ROPE), _bye(close)), reopen)] if Artifacts.has("rope") else _bye(close))
				return Quests._say(n, T(SurgeWords.W_AWAY if ReedNight._d().lowen == "told" else SurgeWords.W_STOOD), _bye(close))
		"halla":
			if Surge.halla() == "out" and not Surge._d().has("walked"):
				Surge._d().walked = true
				return Quests._say(n, T(SurgeWords.H_OUT), _bye(close))
			if Surge.halla() in ["saved", "out"] and Run.rand() < .5: return Quests._say(n, T(SurgeWords.H_HOME[floori(Run.rand() * 2) % 2]), _bye(close))
	if Surge.state() != "done" or ReedNight.mode() != "" or Beacon.mode() != "": return {}
	var lines: Array = SurgeWords.A[Surge.halla()].get(id, [])
	return Quests._say(n, T(lines[0]), _bye(close)) if not lines.is_empty() and Run.rand() < .5 else {}


static func _sanna(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := SurgeWords
	if Surge.owed(): return Quests._say(n, T(W.S_DRY), [{"label": T(W.Q_BELT_DRY), "fn": func():
		close.call()
		Surge.belt()}])
	var d := Surge._d()
	var count := T(W.S_NONE) if d.houses == 0 else T(W.S_SOME).format({"n": d.houses})
	if not d.drowned.is_empty(): count += " " + T(W.S_DEAD).format({"names": ", ".join(PackedStringArray(d.drowned.map(func(id): return T(Quests._npc(id).name))))})
	var take := [{"label": T(W.Q_BELT).format({"xp": SurgeData.XP}), "fn": func():
		close.call()
		Surge.finish()}]
	var gives := func() -> Dictionary: return Quests._say(n, T(W.S_BELT), take)
	var her: String = {"saved": W.S_SAVED, "lost": W.S_LOST, "dead": W.S_WITHOUT}[d.halla]
	return Quests._say(n, count, [_to(W.Q_ON, func(): return Quests._say(n, T(her), [_to(W.Q_ON, func(): return Quests._say(n, T(W.S_LIGHT), [_to(W.Q_ON, gives, reopen)]) if d.halla == "lost" else gives.call(), reopen)]), reopen)])


## By the Archive's door, where it is dry.
static func _inside(close: Callable, reopen: Callable) -> Dictionary:
	var W := SurgeWords
	var n := {"id": "halla", "name": T(People.npc("halla").name), "role": T(People.npc("halla").get("role", "")), "c": "#7fc8e8"}
	var box := func(text: String, opts: Array) -> Dictionary: return Quests._say(n, T(text), opts).merged({"portrait": "halla"})
	var d := Surge._d()
	if d.get("met", false): return box.call(W.H_STILL, _bye(close))
	var come := [_to(W.Q_COME, func():
		d.met = true
		Save.save()
		return box.call(W.H_COME, _bye(close)), reopen)]
	return box.call(W.H_IN, come + [_to(W.Q_NOBODY, func(): return box.call(W.H_NOBODY, come), reopen)])

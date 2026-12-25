class_name ColossusTalk
## Who says what in "A heap of stones" (v0.119), and with the quarry at work. Words in ColossusWords; where the quest is, in Colossus.

static func T(s: String) -> String: return TranslationServer.translate(s)


## Asked before the night's own words (Quests.talk).
static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Run.zone == null or Run.zone.id != QuarryData.ZONE or not QuarryData.PEOPLE.has(id) or Karma.hostile(QuarryData.ZONE): return {}
	var bye := QuarryTalk._bye(close)
	if Colossus.works(): return _at_work(id, n, bye)
	if id != "thora": return {}
	if Colossus.state() == "over": return _over(n, close, reopen)
	if Colossus.state() == "fight": return Quests._say(n, T(ColossusWords.T_AGAIN), QuarryTalk._bye(close, ColossusWords.Q_AGAIN))
	return _first(n, close, reopen) if Colossus.due() else {}


static func _first(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var how := "turned" if OpenDoor.turned() else "dead" if not OpenDoor._d().dead.is_empty() else OpenDoor.end()
	var go := {"label": T(ColossusWords.Q_GO), "fn": func():
		close.call()
		Colossus.down()}
	var later := QuarryTalk._bye(close, ColossusWords.LATER)
	# (once she has told you of it, she talks of the rest too, and is ready whenever you are)
	if Colossus._d().get("offered", false) and Run.rand() < .6:
		var other := OpenDoorTalk.talk("thora", n, close, reopen)
		if not other.is_empty(): return Quests._say(n, other.text, [go] + later)
	Colossus._d().offered = true
	return Quests._say(n, T(ColossusWords.T_FIRST[how]), [go, {"label": T(ColossusWords.Q_READY), "fn": func(): QuarryTalk._next("thora", T(ColossusWords.T_READY), [go] + later, reopen)}] + later)


static func _over(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var how := "lost" if not Colossus._d().dead.is_empty() else "some" if not OpenDoor._d().dead.is_empty() else "all"
	var take := {"label": T(DoorWords.Q_TAKE).format({"xp": Colossus.reward()}), "fn": func():
		close.call()
		Colossus.finish()}
	return Quests._say(n, T(ColossusWords.T_OVER[how]), [{"label": T(ColossusWords.Q_NOW), "fn": func(): QuarryTalk._next("thora", T(ColossusWords.T_NOW_NO_AILA if OpenDoor.fell("aila") else ColossusWords.T_NOW), [take], reopen)}])


## Most of the time, the work; the rest, what the night or that day left in them.
static func _at_work(id: String, n: Dictionary, bye: Array) -> Dictionary:
	if id == "berit" and OpenDoor.turned(): return Quests._say(n, QuarryTalk._one(ColossusWords.B_SHUT if Run.rand() < .5 else DoorWords.AFTER.turned.berit), bye)
	if Run.rand() > (.75 if OpenDoor._d().dead.is_empty() else .6): return {}
	if not Colossus._d().dead.is_empty() and ColossusWords.LOST_ONE.has(id) and Run.rand() < .5: return Quests._say(n, QuarryTalk._one(ColossusWords.LOST_ONE[id]), bye)
	var lines: Array = ColossusWords.AT_WORK[id].duplicate()
	# (what speaks of somebody who isn't there any more is not said)
	if id == "ansel" and OpenDoor.fell("roald"): lines.pop_back()
	return Quests._say(n, QuarryTalk._one(lines), bye)

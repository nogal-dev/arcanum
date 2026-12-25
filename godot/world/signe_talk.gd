class_name SigneTalk
## Who says what in "Three and one" (v0.120): Thora, Dunstan, Rook on his rope, and everybody afterwards, by who you told and what.
## Words in SigneWords; where the quest is, in Signe.

static func T(s: String) -> String: return TranslationServer.translate(s)


## Asked before anything else at the quarry (Quests.talk).
static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Run.zone == null: return {}
	if Run.zone.id == SigneData.ZONE: return _in_there(n, close) if id == "thora" else {}
	if Run.zone.id != QuarryData.ZONE or not Colossus.works(): return {}
	if id == "rook": return _rook(n, close, reopen)
	if Signe.cold(): return Quests._say(n, T(SigneWords.COLD[id]), QuarryTalk._bye(close)) if SigneWords.COLD.has(id) else {}
	if Karma.hostile(QuarryData.ZONE): return {}
	if id == "thora":
		var hers := _thora(n, close, reopen)
		if not hers.is_empty(): return hers
	if id == "dunstan":
		var his := _dunstan(n, close, reopen)
		if not his.is_empty(): return his
	return _after(id, n, close)


# ---------------------------------------------------------------- Thora

static func _thora(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Signe._d()
	var bye := QuarryTalk._bye(close)
	if d.state == "":
		var take := {"label": T(SigneWords.Q_TAKE), "fn": func():
			Signe.begin()
			QuarryTalk._next("thora", (T(SigneWords.T_CANARY) + " " if Artifacts.has("canary") else "") + T(SigneWords.T_LOOK), _knows(close, reopen) + bye, reopen)}
		var who := {"label": T(SigneWords.Q_WHO), "fn": func(): QuarryTalk._next("thora", T(SigneWords.T_WHO), [take] + QuarryTalk._bye(close, QuarryWords.Q_LATER), reopen)}
		var ask := T(SigneWords.T_ASK_QUIET if Signe.still() else SigneWords.T_ASK)
		# (once she has asked, she talks of the work too, and it can still be taken up)
		if d.offered and Run.rand() < .5: ask = QuarryTalk._one(ColossusWords.AT_WORK.thora)
		d.offered = true
		return Quests._say(n, ask, [who, take] + QuarryTalk._bye(close, QuarryWords.Q_LATER))
	if Signe.waits(): return _found(n, close, reopen)
	if d.north and not d.heard and d.told != "":
		d.heard = true
		return Quests._say(n, T(SigneWords.T_CLEARED), bye)
	if d.told == "" or (d.told == "none" and d.tag): return Quests._say(n, QuarryTalk._one(SigneWords.T_YET if d.told == "" else SigneWords.AFTER.none.thora), _knows(close, reopen) + bye)
	if d.state == "asked" and Signe.still():
		return Quests._say(n, T(SigneWords.T_QUIET), [{"label": T(QuarryWords.Q_TAKE).format({"xp": Quests.def(SigneData.QUEST).xp}), "fn": func():
			close.call()
			Signe.pay()}])
	return Quests._say(n, T(SigneWords.T_STILL[0]), bye) if d.state == "asked" and Run.rand() < .3 else {}


## What you could tell her now, by what you have found.
static func _knows(close: Callable, reopen: Callable) -> Array:
	var d := Signe._d()
	var next := func(text: String, options: Array) -> void: QuarryTalk._next("thora", T(text), options, reopen)
	if not d.tag:
		if not d.chalk or d.told != "": return []
		return [{"label": T(SigneWords.Q_UP), "fn": func():
			Signe.tell("none")
			next.call(SigneWords.T_UP, QuarryTalk._bye(close))}]
	return [
		{"label": T(SigneWords.Q_TELL), "fn": func(): next.call(SigneWords.T_TELL, [{"label": T(SigneWords.Q_LAMPS), "fn": func():
			next.call(SigneWords.T_LAMPS, [{"label": T(SigneWords.Q_FOUR), "fn": func():
				Signe.tell("thora")
				next.call(SigneWords.T_FOUR, QuarryTalk._bye(close))}])}])},
		{"label": T(SigneWords.Q_LAMP), "fn": func(): next.call(SigneWords.T_LAMP, [{"label": T(SigneWords.Q_QUICK), "fn": func():
			Signe.tell("lamp")
			next.call(SigneWords.T_QUICK, QuarryTalk._bye(close))}])}]


## They cleared the north, and she has been waiting for you by the road.
static func _found(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Signe._d()
	if d.told == "none": return Quests._say(n, T(SigneWords.T_GUIDE_OPEN if d.door else SigneWords.T_GUIDE), [{"label": T(SigneWords.Q_COME), "fn": func():
		close.call()
		Signe.go_with_her()}] + QuarryTalk._bye(close, SigneWords.Q_NOT_YET))
	var too := func():
		QuarryTalk._next("thora", T(SigneWords.T_TOO.lamp if d.told == "lamp" else SigneWords.T_TOO.dunstan), [{"label": T(SigneWords.Q_SILENT), "fn": func():
			Signe.turn_cold()
			QuarryTalk._next("thora", T(SigneWords.T_GO), QuarryTalk._bye(close), reopen)}], reopen)
	return Quests._say(n, T(SigneWords.T_WAITS), [{"label": T(SigneWords.Q_SPARE), "fn": too}, {"label": T(SigneWords.Q_SILENT), "fn": too}])


## In the gallery, with you: before the door, and before her sister.
static func _in_there(n: Dictionary, close: Callable) -> Dictionary:
	if not Signe.w.has("saw"): return Quests._say(n, T(SigneWords.G_OPEN), QuarryTalk._bye(close, SigneWords.Q_SILENT))
	return Quests._say(n, T(SigneWords.G_SEE), [{"label": T(SigneWords.Q_HELP), "fn": func():
		close.call()
		Signe.carried()}])


# ---------------------------------------------------------------- Dunstan and Rook

static func _dunstan(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Signe._d()
	var bye := QuarryTalk._bye(close)
	if d.told == "dunstan" and not Signe.beside(): return Quests._say(n, T(SigneWords.D_SOON), bye)
	if not d.tag or not d.told in ["", "none"] or Signe.cleared(): return {}
	var after := func(quick: String, text: String) -> Dictionary: return {"label": T(SigneWords.Q_TRUTH if quick == "truth" else SigneWords.Q_LIE), "fn": func():
		Signe.tell("dunstan", quick)
		QuarryTalk._next("dunstan", T(text), bye, reopen)}
	return Quests._say(n, QuarryTalk._one(ColossusWords.AT_WORK.dunstan), [{"label": T(SigneWords.Q_TAG), "fn": func():
		QuarryTalk._next("dunstan", T(SigneWords.D_TAG), [after.call("truth", SigneWords.D_TRUTH), after.call("lie", SigneWords.D_LIE)], reopen)}] + bye)


static func _rook(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Signe._d()
	if d.state != "asked" or d.tag or d.rook or d.told != "": return {}
	return Quests._say(n, QuarryTalk._one(DoorWords.ROOK_TIED), [{"label": T(SigneWords.Q_THREE), "fn": func():
		QuarryTalk._next("rook", T(SigneWords.R_THREE), [{"label": T(SigneWords.Q_CUT), "fn": func():
			d.rook = true
			Sound.play("latch", Run.P.position, -2, 1.5)
			QuarryTalk._next("rook", T(SigneWords.R_TELL), [{"label": T(QuarryWords.Q_BYE), "fn": func():
				# (and he is gone before you have turned round)
				OpenDoor._d().rook = "free"
				Karma.word(QuarryData.ZONE, "bad", 3.0)
				Save.save()
				close.call()}], reopen)}, {"label": T(SigneWords.Q_NO), "fn": close}], reopen)}] + QuarryTalk._bye(close))


# ---------------------------------------------------------------- the days after

static func _after(id: String, n: Dictionary, close: Callable) -> Dictionary:
	var how := Signe.told()
	if how == "" or (how == "thora" and not Signe.gone()) or (how == "dunstan" and not Signe.beside()): return {}
	var own: Array = SigneWords.AFTER[how].get(id, []).duplicate()
	if id == "dunstan" and how == "dunstan": own.append(SigneWords.D_HILL if Signe._d().quick == "truth" else SigneWords.D_NIGHT)
	# (out there he has nothing else to talk about)
	if own.is_empty() or (Run.rand() < .4 and not (id == "dunstan" and Signe.gone())): return {}
	return Quests._say(n, QuarryTalk._one(own), QuarryTalk._bye(close))

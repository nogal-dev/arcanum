class_name QuarryTalk
## Who says what at Greystone Quarry in "Three mouths" (v0.117): Thora, who gives the orders, Jory and his wedges, Dunstan
## and the rest. Words in QuarryWords; where the quest is, in Quarry.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _one(l: Array) -> String: return T(l[floori(Run.rand() * l.size()) % l.size()])
static func _bye(close: Callable, label := QuarryWords.Q_BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(who: String, text: String, options: Array, reopen: Callable) -> void:
	Run.dialog_next = Quests._say(Quests._npc(who), text, options)
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Run.zone == null or Run.zone.id != QuarryData.ZONE or not QuarryData.PEOPLE.has(id): return {}
	var s := Quarry.state()
	# (Dunstan and his road come first: Troubles tells that)
	if id == "dunstan" and Troubles.state("rockslide") == null and s == "": return {}
	if Karma.hostile(QuarryData.ZONE): return Quests._say(n, T(QuarryWords.T_COLD if Quarry.razed() and id == "thora" else QuarryWords.HOSTILE), _bye(close))
	match id:
		"thora": return _thora(n, close, reopen)
		"jory": return _jory(n, close, reopen)
		"dunstan":
			# what you did down in the trench comes before anything else he has to say
			var mem := Troubles.talk(id)
			if mem.get("refuse", false): return {}
			if Quarry.leads(): return Quests._say(n, (mem.get("text", "") + " " + T(QuarryWords.D_LEAD)).strip_edges(), [{"label": T(QuarryWords.Q_LEAD), "fn": func():
				Quarry.lead()
				close.call()}] + _bye(close, QuarryWords.Q_LATER))
			if not mem.is_empty() and s != "held": return Quests._say(n, mem.text, _bye(close))
	if id == "dunstan" and s == "held" and Quarry._d().carts < 3 and Run.rand() < .5: return Quests._say(n, T(QuarryWords.D_DOOR), _bye(close))
	return Quests._say(n, _one(QuarryWords.LINES[id][1 if s == "held" else 0]), _bye(close))


static func _thora(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Quarry._d()
	var s: String = d.state
	if s == "held": return _held(n, close)
	var later := _bye(close, QuarryWords.Q_LATER)
	if s == "":
		if Quarry.razed() and not d.fetched: return Quests._say(n, T(QuarryWords.T_COLD), _bye(close))
		var st = Troubles.state("rockslide")
		var said: String = T(QuarryWords.T_FETCHED if Quarry.razed() else QuarryWords.T_FIRST_BY if st == null else QuarryWords.T_FIRST if st.state == "done" else QuarryWords.T_FIRST_LOST)
		if Quarry.shut() > 0 and not Quarry.razed(): said += " " + T(QuarryWords.T_ALREADY)
		var take := {"label": T(QuarryWords.Q_DO), "fn": func():
			begin()
			if Quarry.shut() < 3: _next("thora", T(QuarryWords.T_HOW), _bye(close, "On my way"), reopen)
			else: reopen.call()}
		return Quests._say(n, said, [{"label": T(QuarryWords.Q_WHY), "fn": func(): _next("thora", T(QuarryWords.T_WHY), [take] + later, reopen)}, take] + later)
	if Quarry.shut() < 3:
		return Quests._say(n, T(QuarryWords.T_LEFT[3 - Quarry.shut()]), [{"label": T(QuarryWords.Q_HOW), "fn": func(): _next("thora", T(QuarryWords.T_HOW), _bye(close, "On my way"), reopen)}] + _bye(close))
	var go := {"label": T(QuarryWords.Q_GO), "fn": func():
		close.call()
		Quarry.begin_march()}
	var said: String = T(QuarryWords.T_READY_AGAIN if d.tries > 0 else QuarryWords.T_READY)
	if d.tries == 0 and Quarry.badly() > 0: said += " " + T(QuarryWords.T_READY_HALF)
	return Quests._say(n, said, [go, {"label": T(QuarryWords.Q_ME), "fn": func(): _next("thora", T(QuarryWords.T_ME), [go] + later, reopen)}] + later)


static func begin() -> void:
	Quarry._d().state = "mouths"
	Commission.start(QuarryData.QUEST)


static func _held(n: Dictionary, close: Callable) -> Dictionary:
	var d := Quarry._d()
	if Save.d.quests.get(QuarryData.QUEST, {}).get("state", "") != "ready": return Quests._say(n, _one(QuarryWords.T_AFTER), _bye(close))
	var xp: int = Quests.def(QuarryData.QUEST).xp
	return Quests._say(n, T(QuarryWords.T_HELD[int(clampf(d.carts, 1, 3))]) + " " + T(QuarryWords.T_REWARD), [{"label": T(QuarryWords.Q_TAKE).format({"xp": xp}), "fn": func():
		Save.d.quests[QuarryData.QUEST].state = "done"
		Save.d.pinned = Save.d.pinned.filter(func(x): return x != QuarryData.QUEST)
		Rules.gain_char_xp(xp)
		QuarryHomes.doors()
		Karma.word(QuarryData.ZONE, "good", QuarryData.WORD[int(clampf(d.carts, 1, 3))])
		Run.toast(T("Reward: +{xp} experience.").format({"xp": xp}), Color("#ffd76a"))
		Save.save()
		close.call()}])


static func _jory(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Quarry._d()
	if d.state == "held": return Quests._say(n, _one(QuarryWords.J_THREW), _bye(close))
	if Quarry.razed() and d.fetched and d.state == "" and not d.get("asked", false):
		# he has come after you to ask why
		var said := func(k: float) -> void:
			d.asked = true
			People.add("jory", "fetched")
			Karma.shift(k)
			var j := Mates.by("jory")
			if j != null:
				Quarry.go_home(j)
			Save.save()
			_next("jory", T(QuarryWords.J_FETCH_BYE), _bye(close), reopen)
		return Quests._say(n, T(QuarryWords.T_FETCH), [{"label": T(QuarryWords.Q_MINE), "fn": func(): said.call(QuarryData.OWN_UP)}, {"label": T(QuarryWords.Q_WAY), "fn": func(): said.call(0.0)}])
	var opts := _bye(close)
	if Quarry.mouth("east") == "" and not Quarry.jory_out() and d.state == "mouths":
		opts = [{"label": T(QuarryWords.Q_JORY), "fn": func():
			Quarry.jory_comes()
			_next("jory", T(QuarryWords.J_COME), _bye(close, "On my way"), reopen)}] + opts
	return Quests._say(n, _one(QuarryWords.J_FIRST), opts)

class_name OpenDoorTalk
## Who says what in "The open door" (v0.118): Dunstan at the stakes, Thora that night and afterwards, each of them by how it
## ended, whoever came to live in the row, and Rook. Words in DoorWords; where the quest is, in OpenDoor.

static func T(s: String) -> String: return TranslationServer.translate(s)


## Asked before anything else at the quarry (Quests.talk).
static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Run.zone == null or Run.zone.id != QuarryData.ZONE: return {}
	if DoorWords.HOMES.has(id): return Quests._say(n, QuarryTalk._one(DoorWords.HOMES[id]), QuarryTalk._bye(close))
	if id == "rook": return Quests._say(n, QuarryTalk._one(DoorWords.ROOK_TIED), QuarryTalk._bye(close))
	if not QuarryData.PEOPLE.has(id): return {}
	if OpenDoor.night(): return _night(id, n, close, reopen)
	if Karma.hostile(QuarryData.ZONE): return {}
	if OpenDoor.state() == "done": return _after(id, n, close)
	return _before(id, n, close, reopen) if OpenDoor.due() else {}


# ---------------------------------------------------------------- before

static func _before(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if id == "thora": return Quests._say(n, T(DoorWords.T_ASK_HIM), QuarryTalk._bye(close))
	if id != "dunstan": return {}
	var later := QuarryTalk._bye(close, QuarryWords.Q_LATER)
	var stay := {"label": T(DoorWords.Q_STAY), "fn": func():
		close.call()
		OpenDoor.dusk()}
	var into := [{"label": T(DoorWords.Q_IN), "fn": func():
		QuarryTalk._next("dunstan", T(DoorWords.D_IN_BEEN if OpenDoor.been() else DoorWords.D_IN), [stay] + later, reopen)}]
	# (with a cart short, a piece of the barrier came off his house)
	var door := [{"label": T(DoorWords.Q_DOOR), "fn": func(): QuarryTalk._next("dunstan", T(QuarryWords.D_DOOR), into + later, reopen)}] if Quarry._d().carts < 3 else []
	return Quests._say(n, T(DoorWords.D_LOOK), into + door + later)


# ---------------------------------------------------------------- the night

static func _night(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := OpenDoor._d()
	if OpenDoor.over():
		if id == "thora": return _reward(n, close, reopen)
		return Quests._say(n, QuarryTalk._one(DoorWords.SHORT[id]), QuarryTalk._bye(close)) if DoorWords.SHORT.has(id) else {}
	if id != "thora": return Quests._say(n, T(DoorWords.M_SEVEN) if id == "merrin" and d.few else QuarryTalk._one(DoorWords.WAIT[id]), QuarryTalk._bye(close))
	if OpenDoor.dealt(): return _asks(n, close, reopen)
	var go := [{"label": T(DoorWords.Q_GO), "fn": close}]
	var said := T(DoorWords.T_NIGHT)
	if Bandits.friendly(QuarryData.ZONE): said += " " + T(DoorWords.T_FRIEND)
	elif d.few: said += " " + T(DoorWords.T_KNOW_YOU)
	return Quests._say(n, said, [{"label": T(DoorWords.Q_HOW), "fn": func(): QuarryTalk._next("thora", T(DoorWords.T_HOW), go, reopen)}] + go)


## You come back up with a word given to somebody else.
static func _asks(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var lie := {"label": T(DoorWords.Q_LIE), "fn": func():
		QuarryTalk._next("thora", T(DoorWords.T_LIE), [{"label": T(DoorWords.Q_LIE2), "fn": func():
			QuarryTalk._next("thora", T(DoorWords.T_LIE2), [{"label": T(QuarryWords.Q_BYE), "fn": func():
				close.call()
				OpenDoor.dawn("deal")}], reopen)}], reopen)}
	var truth := {"label": T(DoorWords.Q_TRUTH), "fn": func():
		QuarryTalk._next("thora", T(DoorWords.T_TRUTH), [{"label": T(DoorWords.Q_GO), "fn": func():
			close.call()
			OpenDoor.told()}], reopen)}
	return Quests._say(n, T(DoorWords.T_WELL), [truth, lie])


static func _reward(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := OpenDoor._d()
	var how := "seen" if d.seen else "unseen"
	var said: String = DoorWords.T_UNSEEN.get(d.rook, DoorWords.T_UNSEEN.tied) if how == "unseen" else DoorWords.T_SEEN if d.dead.is_empty() else DoorWords.T_SEEN_DEAD
	var xp: int = Quests.def(DoorData.QUEST).xp + (DoorData.EXTRA if how == "unseen" else 0)
	var take := {"label": T(DoorWords.Q_TAKE).format({"xp": xp}), "fn": func():
		close.call()
		OpenDoor.dawn(how)}
	var rook: String = DoorWords.T_ROOK.get(d.rook, DoorWords.T_ROOK.free)
	return Quests._say(n, T(said), [{"label": T(DoorWords.Q_ROOK), "fn": func(): QuarryTalk._next("thora", T(rook) + " " + T(DoorWords.T_DOOR), [take], reopen)}])


# ---------------------------------------------------------------- the days after

## What it left in each of them; now and then, what they always say.
static func _after(id: String, n: Dictionary, close: Callable) -> Dictionary:
	var d := OpenDoor._d()
	var how := "turned" if OpenDoor.turned() else String(d.end)
	var own: Array = DoorWords.AFTER[how].get(id, [])
	var sad: bool = not d.dead.is_empty()
	if how == "seen" and sad: own = DoorWords.B_ALONE if id == "berit" and OpenDoor.fell("ansel") else DoorWords.DEAD.get(id, own)
	if id == "dunstan" and how in ["unseen", "seen"]: own = DoorWords.D_ROOK.get(d.rook, [])
	if own.is_empty() or (not sad and Run.rand() < .3): return {}
	return Quests._say(n, QuarryTalk._one(own), QuarryTalk._bye(close))


# ---------------------------------------------------------------- Rook

## The one by the door, taken from behind, or beaten, or spoken to as one of theirs.
static func rook(npc_id: String, close: Callable, reopen: Callable) -> Dictionary:
	var e: Enemy = OpenDoor.rook() if npc_id == "night:rook" else Bandits.asking_near(Run.P.position, 200)
	if e == null or e.role != "rook": return {}
	var d := OpenDoor._d()
	if OpenDoor.dealt(): return _says(e, DoorWords.R_WORK, QuarryTalk._bye(close))
	var three := _answers(e, close, reopen)
	if d.seen: return _says(e, DoorWords.R_SEEN, three)
	var offer := {"label": T(DoorWords.Q_LISTEN), "fn": func():
		Run.dialog_next = _says(e, DoorWords.R_OFFER_BLOOD if d.killed > 0 else DoorWords.R_OFFER, [{"label": T(DoorWords.Q_DEAL), "fn": func():
			OpenDoor.give_nights()
			Run.dialog_next = _says(e, DoorWords.R_DEAL, QuarryTalk._bye(close))
			reopen.call()}] + three)
		reopen.call()}
	return _says(e, DoorWords.R_FRIEND if npc_id == "night:rook" else DoorWords.R_TAKEN if Quarry.mouth("east") == "whole" else DoorWords.R_TAKEN_HALF, [offer] + three)


static func _says(e: Enemy, text: String, options: Array) -> Dictionary:
	return {"name": T(e.def.name), "role": T(DoorWords.ROOK_ROLE), "c": e.def.c, "portrait": e.def.person, "text": T(text), "options": options}


## Let go, tied up or finished, as with anybody who gives up; and he has something to say about the first two.
static func _answers(e: Enemy, close: Callable, reopen: Callable) -> Array:
	var seen: bool = OpenDoor._d().seen
	var then := func(o: Dictionary) -> void:
		close.call()
		OpenDoor.answer(e, o)
	var says := func(text: String, o: Dictionary) -> void:
		Run.dialog_next = _says(e, text, [{"label": T(QuarryWords.Q_BYE), "fn": func(): then.call(o)}])
		reopen.call()
	return [
		{"label": T(DoorWords.Q_FREE), "fn": func():
			if seen: then.call(BanditData.SPARE)
			else: says.call(DoorWords.R_FREE, BanditData.SPARE)},
		{"label": T(DoorWords.Q_TIE), "fn": func(): says.call(DoorWords.R_TIED, BanditData.BIND)},
		{"label": T(DoorWords.Q_KILL), "fn": func(): then.call(BanditData.FINISH)}]

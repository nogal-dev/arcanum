class_name BeaconTalk
## Who says what in "Three flashes" (v0.127). Words in BeaconWords; where the quest is, in Beacon.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := BeaconWords.BYE) -> Array: return [{"label": T(label), "fn": close}]
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()
static func _to(label: String, box: Callable, reopen: Callable) -> Dictionary: return {"label": T(label), "fn": func(): _next(box.call(), reopen)}


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not Beacon.on(): return {}
	match id:
		"beacon:lisle": return _lisle(close, reopen)
		"beacon:meet": return _meet(close, reopen)
		"abel": return _abel(n, close, reopen)
		"sanna": if Beacon.gone_abel() and Beacon._d().told == "" and ReedNight.mode() == "": return _where(n, close, reopen)
	return _after(id, n, close)


## What each says of it, now and then.
static func _after(id: String, n: Dictionary, close: Callable) -> Dictionary:
	if Beacon.state() != "done" or Beacon.mode() != "" or ReedNight.mode() != "" or Witch.state() in ["asked", "tell"]: return {}
	var A: Dictionary = BeaconWords.A
	var lines: Array = A.lit.get(id, []) if Beacon.lit() and not Beacon.gone_abel() else A.gone.get(id, []) if Beacon.gone_abel() else []
	if not Beacon._d().dead.is_empty() and id in ["sanna", "tilde", "marl", "abel"]:
		# (she speaks of him, and he of her)
		if not id in ["tilde", "marl"] or Beacon.fallen("marl" if id == "tilde" else "tilde"): lines = A.dead[id] + lines
	return Quests._say(n, T(lines[floori(Run.rand() * lines.size()) % lines.size()]), _bye(close)) if not lines.is_empty() and Run.rand() < .5 else {}


# ---------------------------------------------------------------- Abel

static func _abel(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := BeaconWords
	var d := Beacon._d()
	if ReedNight.mode() != "" or Sinking.out() or not Beacon.due(): return {}
	if d.state == "done":
		var said := _after("abel", n, close) if not d.dead.is_empty() else {}
		return said if not said.is_empty() else Quests._say(n, T(W.A_HOME[floori(Run.rand() * 3) % 3]), _bye(close))
	if d.state == "tell":
		if d.el != "": return Quests._say(n, T(W.A_GLASS), [{"label": T(W.Q_TAKE).format({"xp": BeaconData.XP}), "fn": func():
			close.call()
			Beacon.finish()}])
		var how: String = T(W.A_FOUGHT)
		if Beacon.mode() == "eve": how = T(W.A_STOPPED) if d.end == "out" else T(W.A_TRAPPED) if d.dead.is_empty() else T(W.A_DEAD).format({"names": _names(d.dead)})
		return Quests._say(n, how, [{"label": T(W.Q_LIGHT), "fn": func():
			close.call()
			Beacon.up()}] + (_bye(close, W.LATER) if Beacon.mode() == "" else []))
	if d.offer > 0: return _offered(n, close, reopen)
	if d.state == "asked": return Quests._say(n, T(W.A_STILL), _bye(close))
	var will := {"label": T(W.Q_DO), "fn": func():
		Beacon.begin()
		_next(Quests._say(n, T(W.A_GO), _bye(close)), reopen)}
	return Quests._say(n, T(W.A_CALL), [_to(W.Q_FLASH, func(): return Quests._say(n, T(W.A_FLASH), [will] + _bye(close, W.LATER)), reopen), will] + _bye(close, W.LATER))


static func _names(ids: Array) -> String:
	var out := T(Quests._npc(ids[0]).name)
	for i in range(1, ids.size()): out = T(BeaconWords.AND).format({"a": out, "b": T(Quests._npc(ids[i]).name)}) if i == ids.size() - 1 else out + ", " + T(Quests._npc(ids[i]).name)
	return out


## You have heard what they want of him.
static func _offered(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := BeaconWords
	var d := Beacon._d()
	var sell := _to(W.Q_SELL, func(): return Quests._say(n, T(W.A_SELL), [{"label": T(W.Q_ROW), "fn": func():
		d.help = []
		close.call()
		Beacon.evening("sold")}] + _bye(close, W.LATER)), reopen)
	var trap := _to(W.Q_TRAP, func():
		d.help = []
		return Quests._say(n, T(W.A_TRAP) + (" " + T(W.A_BOY) if Sinking._d().perkin and not ReedNight.lost("perkin") else ""), _crew(n, close, reopen)), reopen)
	return Quests._say(n, T(W.A_STILL if d.state == "asked" else W.A_CALL), [_to(W.Q_OFFER, func(): return Quests._say(n, T(W.A_OFFER), [trap, sell] + _bye(close, W.LATER)), reopen)] + _bye(close))


## Whoever you ask, says yes: it's you who knows whom to ask.
static func _crew(n: Dictionary, close: Callable, reopen: Callable) -> Array:
	var W := BeaconWords
	var d := Beacon._d()
	var out := []
	for id in Beacon.friends():
		if d.help.has(id): continue
		var who := Quests._npc(id)
		out.append({"label": T(W.Q_ASK).format({"name": T(who.name)}), "fn": func():
			d.help.append(id)
			var said: String = W.YES.marl_free if id == "marl" and ReedNight._d().marl_is == "" else W.YES[id]
			_next(Quests._say(who, T(said), [_to(W.Q_ON, func(): return Quests._say(n, T(W.A_WHO), _crew(n, close, reopen)), reopen)]), reopen)})
	var go := {"label": T(W.Q_TONIGHT), "fn": func():
		if d.help.is_empty() and not Beacon.w.has("alone"):
			Beacon.w.alone = true
			_next(Quests._say(n, T(W.A_NONE), _crew(n, close, reopen)), reopen)
			return
		close.call()
		Beacon.evening("trap")}
	return out + [go] + (_bye(close, W.LATER) if out.is_empty() or d.help.is_empty() else [])


# ---------------------------------------------------------------- Lisle

static func _box(text: String, opts: Array) -> Dictionary:
	return {"name": T(BeaconWords.LISLE), "role": T(BeaconWords.ROLE), "c": "#8a4a5a", "portrait": "lisle", "text": text, "options": opts}


static func _lisle(close: Callable, reopen: Callable) -> Dictionary:
	var W := BeaconWords
	var d := Beacon._d()
	var l := Beacon.by("lisle")
	if l != null and l.yielded == "tied": return _box(T(W.L_TIED), [_to(W.Q_BUYS, func():
		People.add("lisle", "beacon_town")
		return _box(T(W.L_BUYS), _bye(close)), reopen)] + _bye(close))
	var out := _to(W.Q_OUT, func(): return _box(T(W.L_OUT), [{"label": T(W.Q_ON), "fn": func():
		close.call()
		Beacon.fight()}]), reopen)
	if d.end == "sold": return _box(T(W.L_AFTER), [out] + _bye(close))
	People.add("lisle", "beacon_table")
	var yes := func() -> Array: return [{"label": T(W.Q_YES), "fn": func():
		d.yes = true
		if d.state == "": Beacon.begin()
		_next(_box(T(W.L_YES), _bye(close)), reopen)}, _to(W.Q_THINK, func(): return _box(T(W.L_THINK), _bye(close)), reopen), out]
	var irons := func() -> Array: return [] if not d.crates or d.offer >= BeaconData.SHARE_MORE else [_to(W.Q_IRONS, func():
		d.offer = BeaconData.SHARE_MORE
		Save.save()
		return _box(T(W.L_IRONS).format({"c": Purse.say(d.offer)}), yes.call()), reopen)]
	var want := _to(W.Q_WANT, func():
		d.offer = maxi(d.offer, BeaconData.SHARE)
		Save.save()
		return _box(T(W.L_WANT).format({"c": Purse.say(d.offer)}), irons.call() + yes.call()), reopen)
	if d.offer > 0: return _box(T(W.L_AGAIN if d.yes else W.L_THINK), irons.call() + (yes.call().slice(1) if d.yes else yes.call()) + _bye(close))
	return _box(T(W.L_SIT), [_to(W.Q_DARK, func(): return _box(T(W.L_DARK), [want, out]), reopen), want, out])


## On the quay, that evening.
static func _meet(close: Callable, reopen: Callable) -> Dictionary:
	var W := BeaconWords
	var abel := Quests._npc("abel")
	if Beacon.mode() != "eve" or Beacon.w.ph != "meet":
		close.call()
		return {}
	var then: Array
	if Beacon.w.how == "trap": then = [{"label": T(W.Q_NOW), "fn": func():
		close.call()
		Beacon.spring()}]
	else: then = [_to(W.Q_ON, func():
		Beacon.w.seized = true
		Beacon.w.abel.still_as = "held"
		return _box(T(W.M_HOLD), [_to(W.Q_ON, func(): return Quests._say(abel, T(W.M_LOOK), [
			_to(W.Q_SILENT, func(): return _box(T(W.M_SOLD), [{"label": T(W.Q_TAKE_IT), "fn": func():
				close.call()
				Beacon.sold()}]), reopen),
			{"label": T(W.Q_STOP), "fn": func():
				close.call()
				Beacon.stop()}]), reopen)]), reopen)]
	return _box(T(W.M_LISLE), [_to(W.Q_ON, func(): return Quests._say(abel, T(W.M_ABEL), then), reopen)])


# ---------------------------------------------------------------- the village asks

static func _where(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := BeaconWords
	var d := Beacon._d()
	var told := func(what: String) -> void:
		d.told = what
		People.add("sanna", "beacon_" + ("told_lost" if what == "lost" else what))
		Save.save()
	if d.end == "lost": return Quests._say(n, T(W.S_WHERE), [_to(W.Q_TOOK, func():
		told.call("lost")
		return Quests._say(n, T(W.S_LOST), _bye(close)), reopen)])
	return Quests._say(n, T(W.S_WHERE), [_to(W.Q_STAYED, func():
		told.call("stayed")
		Karma.shift(-3)
		return Quests._say(n, T(W.S_STAYED), _bye(close)), reopen), _to(W.Q_TRUTH, func():
		told.call("truth")
		Karma.shift(3)
		Karma.word(BeaconData.ZONE, "bad", BeaconData.SOLD_WORD)
		return Quests._say(n, T(W.S_TRUTH), _bye(close)), reopen)])

class_name SillTalk
## Who says what in "One single stone" (v0.121): Sergeant Aldith at the gate, Thora (or Jory, if she has closed the row to you), whoever
## has the chalk, Berit and Ansel in front of the ring, and Rusk, who was to have fetched one of them. Words in SillWords; where the
## quest is, in Sill.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, label := QuarryWords.Q_BYE) -> Array: return QuarryTalk._bye(close, label)


## Asked before anything else in both places (Quests.talk).
static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Run.zone == null: return {}
	if Run.zone.id == SillData.GATE:
		if Karma.hostile(SillData.GATE) or Lamps.night(): return {}
		return _aldith(n, close, reopen) if id == "gate_sergeant" else _rusk(n, close, reopen) if id == "carter" else {}
	if Run.zone.id != QuarryData.ZONE or Sill.state() == "" or Karma.hostile(QuarryData.ZONE): return {}
	if Signe.waits() and id == "thora": return {}
	if Sill.state() == "asked": return _three(id, n, close, reopen) if id == ("jory" if Signe.cold() else "thora") else {}
	if not Sill.looking(): return _after(id, n, close)
	if id == "jory":
		var his := _jory(n, close, reopen)
		if not his.is_empty(): return his
	if id == Sill.chalk(): return _chalk(id, n, close, reopen)
	if id in ["berit", "ansel"]: return _front(n, close, reopen)
	if id == "thora" and not Signe.cold() and Run.rand() < .6: return Quests._say(n, QuarryTalk._one(SillWords.T_YET), _ways(id, close, reopen, true))
	return {}


# ---------------------------------------------------------------- the gate

static func _aldith(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var bye := _bye(close)
	match Sill.state():
		"":
			if not Sill.due() or Hush.quiet(): return {}
			return Quests._say(n, T(SillWords.A_ASK), [{"label": T(SillWords.Q_WHAT), "fn": func():
				QuarryTalk._next("gate_sergeant", T(SillWords.A_WHAT), [{"label": T(SillWords.Q_TAKE), "fn": func():
					Sill.begin()
					QuarryTalk._next("gate_sergeant", T(SillWords.A_TAKE), bye, reopen)}] + _bye(close, SillWords.Q_LATER), reopen)}] + _bye(close, SillWords.Q_LATER))
		"asked", "told": return Quests._say(n, QuarryTalk._one(SillWords.A_YET), bye) if Run.rand() < .7 else {}
		"laid":
			var d := Sill._d()
			if not d.seen: return Quests._say(n, T(SillWords.A_COMING), bye)
			return Quests._say(n, T(SillWords.A_PAY["cracked" if not d.good else d.how]), [{"label": T(SillWords.Q_PAY).format({"xp": Quests.def(SillData.QUEST).xp}), "fn": func():
				close.call()
				Sill.pay()}])
	if Sill.split():
		if not Sill._d().broke:
			Sill.broke()
			return Quests._say(n, T(SillWords.A_BROKE if Sill._d().knew else SillWords.A_BROKE_UNKNOWN), [{"label": T(SigneWords.Q_SILENT), "fn": close}])
		return Quests._say(n, QuarryTalk._one(SillWords.A_BROKE_AFTER), bye) if Run.rand() < .6 else {}
	return Quests._say(n, QuarryTalk._one(SillWords.A_AFTER["cracked" if not Sill._g("good", true) else Sill.how()]), bye) if Run.rand() < .6 else {}


static func _rusk(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Sill.how() != "found" or not Sill.state() in ["laid", "done"]: return {}
	var d := Sill._d()
	if d.rusk: return Quests._say(n, T(SillWords.R_AFTER), _bye(close)) if Run.rand() < .4 else {}
	return Quests._say(n, T(SillWords.R_FOUND).format({"n": d.number}), [{"label": T(SillWords.Q_FOUND), "fn": func():
		d.rusk = true
		People.add("carter", "sill_number")
		Save.save()
		QuarryTalk._next("carter", T(SillWords.R_HERE), _bye(close), reopen)}])


# ---------------------------------------------------------------- the quarry: three ways

static func _three(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var said := QuarryTalk._one(SigneWords.COLD[id] if Signe.cold() and SigneWords.COLD.get(id) is Array else ColossusWords.AT_WORK[id])
	return Quests._say(n, said, [{"label": T(SillWords.Q_STONE), "fn": func():
		QuarryTalk._next(id, T(SillWords.J_THREE if id == "jory" else SillWords.T_THREE), [{"label": T(SillWords.Q_WAYS), "fn": func():
			Sill.tell()
			QuarryTalk._next(id, T(SillWords.T_WAYS), _ways(id, close, reopen), reopen)}], reopen)}] + _bye(close))


## What else there is to ask of it; again: also which the three were.
static func _ways(id: String, close: Callable, reopen: Callable, again := false, done := []) -> Array:
	var out := []
	var ask := func(label: String, text: String) -> void:
		if not done.has(label): out.append({"label": T(label), "fn": func(): QuarryTalk._next(id, T(text), _ways(id, close, reopen, false, done + [label]), reopen)})
	if again: ask.call(SillWords.Q_WAYS, SillWords.T_WAYS)
	ask.call(SillWords.Q_HEAR, SillWords.T_HEAR)
	ask.call(SillWords.Q_THIRD, SillWords.T_THIRD_ONE if OpenDoor.fell("ansel") else SillWords.T_THIRD)
	return out + _bye(close)


static func _jory(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Sill.cutting(): return {}
	match Sill._d().cut:
		"":
			var alone := ["roald", "aila"].all(func(x): return Mates.by(x) == null or Sill.post(x) == SillData.CHALKS)
			return Quests._say(n, T(SillWords.J_READY) + (" " + T(SillWords.J_ALONE) if alone else ""), [{"label": T(SillWords.Q_CUT), "fn": func():
				close.call()
				Sill.start_cut()}] + _bye(close, SillWords.Q_NOT_YET))
		"good": return Quests._say(n, T(SillWords.J_LOOSE_COLD if Signe.cold() else SillWords.J_LOOSE), [{"label": T(SillWords.Q_SEND), "fn": func():
			close.call()
			People.add("jory", "sill_cut")
			Sill.send("cut", true)}] + _bye(close, SillWords.Q_NOT_YET))
		"cracked": return Quests._say(n, T(SillWords.J_SPLIT), [{"label": T(SillWords.Q_LEAVE), "fn": func():
			Sill._d().cut = "bench"
			Karma.shift(SillData.KARMA.leave)
			People.add("jory", "sill_bench")
			Save.save()
			QuarryTalk._next("jory", T(SillWords.J_LEAVE), _bye(close), reopen)}, {"label": T(SillWords.Q_ANYWAY), "fn": func():
			Karma.shift(SillData.KARMA.dust)
			Sill._d().knew = true
			People.add("jory", "sill_dust")
			Sill.send("cut", false)
			QuarryTalk._next("jory", T(SillWords.J_ANYWAY), _bye(close), reopen)}])
	return {}


## Whoever has the chalk writes down the number you say.
static func _chalk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var opts := []
	for i in SillData.STONES.size():
		var q: Array = SillData.STONES[i]
		opts.append({"label": T(SillWords.Q_NUMBER).format({"n": q[3]}), "fn": func():
			var again := [{"label": T(SillWords.Q_AGAIN), "fn": close}]
			var text: String = SillWords.M_CROSS if q[4].contains("cross") else SillWords.M_WAVE if q[4].contains("wave") else SillWords.M_SURE
			var sure := [] if text != SillWords.M_SURE else [{"label": T(SillWords.Q_SURE), "fn": func():
				Sill.send("found", i == Sill._d().sound, q[3])
				QuarryTalk._next(id, T(SillWords.M_CHALK), _bye(close), reopen)}]
			QuarryTalk._next(id, T(text).format({"n": q[3]}), sure + again, reopen)})
	return Quests._say(n, T(SillWords.M_HERE[["merrin", "roald"].find(id) if id in ["merrin", "roald"] else 2]), opts + _bye(close, SillWords.Q_LISTEN))


## The two of them, in front of the ring.
static func _front(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Sill._d().shoved: return Quests._say(n, QuarryTalk._one(SillWords.AFTER.quiet[n.id]), _bye(close))
	var one := OpenDoor.fell("ansel")
	var berit := func(text: String, options: Array) -> void: QuarryTalk._next("berit", T(text), options, reopen)
	var peace := {"label": T(SillWords.Q_PEACE_ONE if one else SillWords.Q_PEACE), "fn": func(): berit.call(SillWords.B_PEACE, _bye(close))}
	var shove := {"label": T(SillWords.Q_SHOVE_ONE if one else SillWords.Q_SHOVE), "fn": func():
		close.call()
		Sill.shove()}
	var aside := {"label": T(SillWords.Q_ASIDE_ONE if one else SillWords.Q_ASIDE), "fn": func():
		if one: berit.call(SillWords.B_ASIDE, [peace, shove])
		else: berit.call(SillWords.B_ASIDE, [{"label": T(SigneWords.Q_SILENT), "fn": func(): QuarryTalk._next("ansel", T(SillWords.A_ASIDE), [peace, shove], reopen)}])}
	return Quests._say(Quests._npc("berit"), T(SillWords.B_NO), [{"label": T(SillWords.Q_BEST), "fn": func(): berit.call(SillWords.B_BEST, [aside, peace])}, aside] + _bye(close))


# ---------------------------------------------------------------- the days after

static func _after(id: String, n: Dictionary, close: Callable) -> Dictionary:
	if Signe.cold() and id != "jory": return {}
	if not Sill.state() in ["laid", "done"] and not Sill.broken(): return {}
	var own: Array = SillWords.AFTER.get(Sill.what(), {}).get(id, []).duplicate()
	if id == "jory" and Sill._g("cut", "") == "bench": own.append(SillWords.J_BENCH)
	if id == "jory" and Sill.split() and Sill.how() == "found": own = [SillWords.J_NOT_MINE]
	if id == "merrin" and Sill.how() == "found" and not Sill._g("good", true): own = [SillWords.M_WRONG]
	return Quests._say(n, QuarryTalk._one(own), _bye(close)) if not own.is_empty() and Run.rand() < .5 else {}

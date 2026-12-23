class_name HushTalk
## Who says what in "The quarter that goes quiet" (v0.111, docs/capital-silencio.md): Orsola, the avenue's guard and the
## sergeant, Fenn, Osanna, the yard where you are asked, and what the quarter has to say afterwards. Words in HushWords;
## where the quest is, in Hush.


static func T(s: String) -> String: return TranslationServer.translate(s)


## How many commissions you have done for the workshops.
static func jobs() -> int:
	return WorldData.QUESTS.filter(func(q): return q.goal.kind == "work" and q.id != HushData.QUEST and Save.d.quests.get(q.id, {}).get("state", "") == "done").size()


static func _bye(close: Callable, label := "Farewell") -> Array: return [{"label": T(label), "fn": close}]
static func _one(l: Array) -> String: return T(l[floori(Run.rand() * l.size()) % l.size()])


## Say something and then something else: shows the next words in the same window.
static func _next(who: String, text: String, options: Array, reopen: Callable) -> void:
	Run.dialog_next = Quests._say(Quests._npc(who), text, options)
	reopen.call()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Hush._d()
	var s: String = d.state
	if Run.zone == null: return {}
	var zone: String = Run.zone.id
	if zone == CellarData.ZONE: return _osanna(n, close, reopen) if id == "osanna" else {}
	if zone == "workshops":
		if id == "gate_sergeant":
			if s == "keys": return _seal_off(n, close, reopen)
			if s == "yard": return _yard(n, close, reopen)
		if s == "yard": return Quests._say(n, T(HushWords.YARD_WAIT) if id == "wheel_master" else _one(HushWords.HUSHED), _bye(close, "Leave"))
		if Hush.quiet(): return Quests._say(n, T(HushWords.LINNET) if id == "weaver" else _one(HushWords.HUSHED), _bye(close, "Leave"))
		if s == "done" and Hush.in_crowd(id):
			var e: String = d.end
			return Quests._say(n, T(HushWords.STILL_OSANNA[e]) if id == "osanna" else T(HushWords.STILL_ALDITH) if id == "gate_sergeant" else _one(HushWords.STILL_THERE[e]), _bye(close))
		if s == "keys":
			match id:
				"wguard": if d.seal == "": return _guard(n, close, reopen)
				"wheel_apprentice": if not d.shut.has("mid"): return _fenn(n, close, reopen)
		if id == "wheel_master" and s in ["", "keys"] and Workshops.open() and not Karma.hostile("workshops"): return _orsola(n, close, reopen)
	if s != "done": return {}
	# what they make of what you said: once, and then now and then
	var guild := {"master": "sun", "warlock": "ash"}
	if guild.has(id) and not Guild.member(guild[id]): return {}
	var once: Dictionary = HushWords.ONCE[d.end]
	if once.has(id) and not d.said.has(id) and not (id == "gate_sergeant" and zone == "capgate" and not Lamps._d().told):
		d.said.append(id)
		Save.save()
		return Quests._say(n, T(once[id]), _bye(close))
	var after: Dictionary = HushWords.AFTER[d.end]
	if zone == "workshops" and after.has(id) and not Karma.hostile(zone) and Run.rand() < .6: return Quests._say(n, _one(after[id]), _bye(close))
	return {}


static func _orsola(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Hush._d()
	if d.state == "":
		if jobs() < HushData.JOBS:
			if d.early and Run.rand() < .5: return {}
			d.early = true
			return Quests._say(n, T(HushWords.EARLY), _bye(close))
		var take := {"label": T(HushWords.TAKE), "fn": func():
			Hush.begin()
			close.call()}
		return Quests._say(n, T(HushWords.ASK), [{"label": T(HushWords.ASK_HOW), "fn": func(): _next("wheel_master", T(HushWords.HOW), [take] + _bye(close, "Not now"), reopen)}] + _bye(close, "Not now"))
	if d.shut.size() == 2 and not d.shut.has("low"):
		var all := jobs() >= HushData.JOBS_FIX
		return Quests._say(n, T(HushWords.WARN_OK) if all else T(HushWords.WARN).format({"n": jobs()}), [{"label": T(HushWords.READY), "fn": func():
			d.warned = true
			Save.save()
			close.call()}] + ([] if all else [{"label": T(HushWords.LATER), "fn": func():
				d.warned = true
				Save.save()
				close.call()}]))
	return Quests._say(n, T(HushWords.KEYS_TOP if not d.shut.has("top") else HushWords.KEYS_MID if not d.shut.has("mid") else HushWords.KEYS_LOW), _bye(close, "On my way"))


## The seal on the top key house's door, looked at.
static func seal(close: Callable) -> Dictionary:
	return {"name": T(HushWords.SEAL_WHO), "role": T(HushWords.SEAL_ROLE), "c": "#c9b8a0", "text": T(HushWords.SEAL_TEXT), "options": [
		{"label": T(HushWords.SEAL_BREAK), "fn": func():
			Karma.shift(HushData.KARMA.seal)
			Hush.unseal("me")
			Run.toast(T(HushWords.SEAL_BROKEN), Color("#c9b8a0"))
			close.call()},
		{"label": T(HushWords.SEAL_LEAVE), "fn": close}]}


static func _guard(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	return Quests._say(n, T(HushWords.GUARD_ASK), [{"label": T(HushWords.GUARD_WHY), "fn": func():
		Hush.send_for()
		_next("wguard", T(HushWords.GUARD_GOES), _bye(close, "On my way"), reopen)}] + _bye(close, "Not now"))


static func _seal_off(n: Dictionary, close: Callable, _reopen: Callable) -> Dictionary:
	if Hush._d().seal == "asked":
		return Quests._say(n, T(HushWords.ALDITH_SEAL), [{"label": T(HushWords.ALDITH_BREAK), "fn": func():
			Hush.unseal("aldith")
			Run.dialog_next = {}
			close.call()
			Run.people.gate_sergeant.bark = Run.time
			Run.people.gate_sergeant.say = T(HushWords.ALDITH_DONE)
			Run.people.gate_sergeant.say_t = 6.0}])
	return Quests._say(n, T(HushWords.ALDITH_DONE), _bye(close))


static func _fenn(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Hush._d()
	if d.fenn: return Quests._say(n, T(HushWords.FENN_GO), _bye(close))
	if Cellar.holds(): return Quests._say(n, T(HushWords.FENN_HINT), _bye(close))
	return Quests._say(n, T(HushWords.FENN_OFFER), [{"label": T(HushWords.FENN_COME), "fn": func():
		d.fenn = true
		Save.save()
		_next("wheel_apprentice", T(HushWords.FENN_GO), _bye(close, "On my way"), reopen)}] + _bye(close, "Not now"))


static func _osanna(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Hush._d()
	if Cellar.fighting(): return Quests._say(n, T(HushWords.CALLS[1][1]), _bye(close, "Leave"))
	if d.state == "yard": return Quests._say(n, T(HushWords.OSANNA_YARD), _bye(close, HushWords.OSANNA_YARD_ASK))
	if d.met: return Quests._say(n, T(HushWords.OSANNA_READ), _bye(close, HushWords.OSANNA_3_END))
	return Quests._say(n, T(HushWords.OSANNA_1), [{"label": T(HushWords.OSANNA_1_ASK), "fn": func():
		_next("osanna", T(HushWords.OSANNA_2), [{"label": T(HushWords.OSANNA_2_ASK), "fn": func():
			d.met = true
			Save.save()
			_next("osanna", T(HushWords.OSANNA_3), _bye(close, HushWords.OSANNA_3_END), reopen)}], reopen)}])


# ---------------------------------------------------------------- the yard

static func _yard(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Hush._d()
	var text := T(HushWords.ALDITH_ASK)
	if HushWords.ALDITH_ASK_SEAL.has(d.seal): text += " " + T(HushWords.ALDITH_ASK_SEAL[d.seal])
	text += " " + T(HushWords.ALDITH_ASK_END)
	var opts := []
	for what in ["truth", "osanna", "fix"]:
		opts.append({"label": T(HushWords.SAY[what]), "fn": func():
			if what == "fix" and jobs() < HushData.JOBS_FIX:
				_next("wheel_master", T(HushWords.NOT_YET).format({"n": jobs()}), [{"label": T("Go on"), "fn": reopen}], reopen)
				return
			Hush.decide(what)
			_answer(what, 0, close, reopen)})
	return Quests._say(n, text, opts + _bye(close, HushWords.SAY_WAIT))


## What is said when you have spoken, one after another.
static func _answer(what: String, i: int, close: Callable, reopen: Callable) -> void:
	var a: Array = HushWords.ANSWERS[what][i]
	var text: String = a[1] if a[1] != "" else HushWords.FIX_ALDITH.get(Hush._d().seal, HushWords.FIX_ALDITH.me)
	_next(a[0], T(text), [{"label": T(a[2]), "fn": func():
		if i + 1 < HushWords.ANSWERS[what].size(): _answer(what, i + 1, close, reopen)
		else: close.call()}], reopen)

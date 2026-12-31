class_name Runes
## Spell runes (v0.69): what you have, where they are, and the questions the spells ask. Numbers and texts in RuneData.
## Save.d.runes = {"can": learned to inscribe, "have": [ids], "unread": [ids found before you could read them],
## "on": {"fire:orb": [ids]}, "chests": [opened ids], "errand": "" / "asked" / "found" (Brannoc's chisels, v0.70),
## "proven": passed Brannoc's trial}.

static func _d() -> Dictionary:
	if not Save.d.has("runes") or not Save.d.runes is Dictionary: Save.d.runes = {}
	var r: Dictionary = Save.d.runes
	for k in ["have", "unread", "chests"]:
		if not r.has(k): r[k] = []
	if not r.has("on"): r.on = {}
	if not r.has("can"): r.can = false
	if not r.has("errand"): r.errand = ""
	if not r.has("proven"): r.proven = false
	return r


static func proven() -> bool: return _d().proven


static func can() -> bool: return _d().can
static func have() -> Array: return _d().have
static func unread() -> Array: return _d().unread
static func key(el, form) -> String: return "%s:%s" % [el, form]


## The runes on a spell.
static func on(el, form) -> Array:
	if el == null or form == null: return []
	return _d().on.get(key(el, form), [])


static func has(el, form, id: String) -> bool: return on(el, form).has(id)


## Does rune id fit this form?
static func fits(id: String, form) -> bool: return form != null and RuneData.RUNES[id].forms.has(form)


## Rune slots on a spell of this form (0 until you can inscribe).
static func slots(form) -> int:
	if not can() or form == null: return 0
	var L := Rules.level_of(form)
	return RuneData.SLOTS_AT.filter(func(a): return L >= a).size()


## The next form mastery that opens a slot, or -1.
static func next_at(form) -> int:
	var L := Rules.level_of(form)
	for a in RuneData.SLOTS_AT:
		if L < a: return a
	return -1


## Which spell a rune is on, or "".
static func where(id: String) -> String:
	for k in _d().on:
		if _d().on[k].has(id): return k
	return ""


## Inscribe rune id on a spell: it leaves the spell it was on; it needs a free slot here.
static func inscribe(el, form, id: String) -> bool:
	if not have().has(id) or not fits(id, form): return false
	var k := key(el, form)
	var cur: Array = _d().on.get(k, [])
	if cur.has(id): return true
	if cur.size() >= slots(form): return false
	var was := where(id)
	if was != "": _d().on[was].erase(id)
	cur = cur.duplicate()
	cur.append(id)
	_d().on[k] = cur
	return true


static func remove(el, form, id: String) -> void:
	var k := key(el, form)
	if _d().on.has(k): _d().on[k].erase(id)


## A rune found: yours to inscribe, or kept unread until someone teaches you.
static func give(id: String) -> void:
	var r := _d()
	if r.have.has(id) or r.unread.has(id): return
	if r.can: r.have.append(id)
	else: r.unread.append(id)


## Taught to inscribe: the runes you carried become readable.
static func learn() -> void:
	var r := _d()
	r.can = true
	for id in r.unread:
		if not r.have.has(id): r.have.append(id)
	r.unread = []
	Sound.play("learn")
	Run.toast(TranslationServer.translate(RuneData.LEARNED), Color("#b9a8ff"))
	Save.save()


## Can Artificer Brannoc teach you? Anyone not dark (the Order's hall is open to whoever comes in peace).
static func brannoc_teaches() -> bool: return Save.d.get("karma", 0.0) > -20.0


## Inversion: the factor on a spell's speed.
static func pace(el: String, form: String) -> float:
	var row: Dictionary = RuneData.FLIP.get(form, RuneData.FLIP[""])
	return row.get(el, 1.0)


## And how the book says it.
static func pace_text(el: String, form: String) -> String:
	if form == "channel": return TranslationServer.translate(RuneData.FLIP_SAYS[el])
	var f := pace(el, form)
	return TranslationServer.translate(RuneData.FLIP_FAST if f > 1 else RuneData.FLIP_SLOW).format({"n": roundi(absf(f - 1) * 100)})


## What a rune does on this spell, as the book says it.
static func says(id: String, el: String, form: String) -> String:
	var T := func(s: String) -> String: return TranslationServer.translate(s)
	var own: Dictionary = RuneData.ON.get(form, {})
	if own.has(id):
		var s: String = T.call(own[id])
		if form == "shield" and id == "inversion": s = s.format({"a": _num(RuneData.FLIP_SHIELD[el][0]), "b": _num(RuneData.FLIP_SHIELD[el][1])})
		return s
	var more := ""
	if id == "inversion": more = pace_text(el, form)
	elif id == "seeking" and form in ["lance", "orb", "orbit"]: more = T.call(RuneData.SEEK_LANCE if form == "lance" else OrbitData.SEEK_SAYS if form == "orbit" else RuneData.SEEK_ORB_SAYS)
	return (T.call(RuneData.RUNES[id].desc) + " " + more).strip_edges()


static func _num(x: float) -> String:
	var s := String.num(x, 2).trim_suffix(".0")
	return s.replace(".", ",") if TranslationServer.get_locale().begins_with("es") else s


## Someone who could teach you to read the runes you carry. Returns a dialogue, or {} if they have nothing to say of it.
static func talk(npc_id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if can() or unread().is_empty(): return {}
	var T := func(s: String) -> String: return TranslationServer.translate(s)
	var teach := func(text: String, learn_label: String, who: Dictionary) -> Dictionary:
		return Quests._say(who, T.call(text), [{"label": T.call(learn_label), "fn": func():
			learn()
			close.call()}])
	match npc_id:
		"maren":
			if _d().get("maren_told", false): return {}
			return Quests._say(n, T.call(RuneData.MAREN), [{"label": T.call("Farewell"), "fn": func():
				_d().maren_told = true
				Save.save()
				close.call()}])
		"porter":
			# the Order's doorkeeper sends for Brannoc, who comes down to the hall
			if not brannoc_teaches() or Guild.member("ash"): return {}
			var brannoc := _npc("tower2", "artificer")
			# the Order's own are taught at once; anyone else does an errand for him and passes his trial (v0.70)
			if not Guild.member("sun"):
				match _d().errand:
					"asked": return Quests._say(n, T.call(RuneData.ERRAND_WAIT), [{"label": T.call("Farewell"), "fn": close}])
					"found":
						if Run.brannoc_down: return Quests._say(brannoc, T.call(RuneData.BRANNOC_TRIAL), [{"label": T.call(RuneData.TRIAL_BEGIN), "fn": func():
							close.call()
							RuneTrial.start()}])
					_:
						if Run.brannoc_down: return Quests._say(brannoc, T.call(RuneData.BRANNOC_ERRAND), [{"label": T.call(RuneData.ERRAND_OK), "fn": func():
							_d().errand = "asked"
							Save.save()
							close.call()}])
			if Run.brannoc_down: return teach.call(RuneData.BRANNOC_TEACH, RuneData.BRANNOC_LEARN, brannoc)
			return Quests._say(n, T.call(RuneData.PORTER_ASK_SAID), [{"label": T.call(RuneData.PORTER_ASK), "fn": func():
				Run.brannoc_down = true
				reopen.call()}])
		"artificer":
			if not brannoc_teaches(): return Quests._say(n, T.call(RuneData.BRANNOC_DARK), [{"label": T.call("Leave"), "fn": close}])
			return teach.call(RuneData.BRANNOC_TEACH, RuneData.BRANNOC_LEARN, n)
		"blood_sorcerer":
			if not Guild.member("ash"): return {}
			return teach.call(RuneData.ILSABET_TEACH, RuneData.ILSABET_LEARN, n)
	return {}


## Who someone is, from the zone where they stand.
static func _npc(zone_id: String, npc_id: String) -> Dictionary:
	for p in WorldData.ZONES[zone_id].get("npcs", []):
		if p.id == npc_id: return p
	return {}

class_name People
## The people you have dealings with (docs/relaciones.md). Someone gets a page once there is something between you: a
## quest, a lesson, a trouble, a guild, a judgement. Talking is not enough, and fighting neither.
##
## What has happened is read from the rest of the save (facts) each time the game is saved, and what is new is noted
## with the moment it happened, so that later things (a relationship, a diary) can be told from it. Kept in
## Save.d.people by the person's id: {log: [{k: what, at: seconds played, or -1 if from before this was kept, ...}],
## new: something unread}, and Save.d.heard: the things people told you (PeopleData.HEARD).

static func T(s: String) -> String: return TranslationServer.translate(s)
static func rec(id: String) -> Dictionary: return Save.d.get("people", {}).get(id, {})
static func known(id: String) -> bool: return not rec(id).is_empty()
static func listed(id: String) -> bool: return PeopleData.WHERE.has(id)
static func entries(id: String) -> Array: return rec(id).get("log", [])
static func noted(id: String, k: String) -> bool: return entries(id).any(func(e): return e.k == k)
static func unread() -> int: return Save.d.get("people", {}).values().filter(func(r): return r.get("new", false)).size()


# ---------- noting it down ----------
## Everything the save says there is between you and anyone, in the order it can happen: [person, what, more to keep].
static func facts() -> Array:
	var d := Save.d
	var out := []
	for q in WorldData.QUESTS:
		if d.quests.has(q.id): out.append([q.giver, "q:" + q.id, {}])
	for t in TroubleData.TROUBLES:
		var st = d.troubles.get(t.id)
		if st is Dictionary: out.append([t.who, "t:%s:%s" % [t.id, "razed" if st.get("razed", false) else st.get("state", "done")], {"el": st.get("el", "")}])
	for l in d.lessons: out.append(["maren", "l:" + str(l), {}])
	var r: Dictionary = d.runes
	if r.get("maren_told", false): out.append(["maren", "rune", {}])
	if d.get("guild_told", false): out.append(["maren", "hint", {}])
	if r.get("errand", "") != "": out.append(["artificer", "errand", {}])
	if r.get("proven", false): out.append(["artificer", "trial", {}])
	if r.get("can", false) and not noted("artificer", "runes") and not noted("blood_sorcerer", "runes"):
		out.append(["blood_sorcerer" if Guild.member("ash") and not r.get("proven", false) else "artificer", "runes", {}])
	if d.quests.get("c_page", {}).get("state", "") == "done": out.append(["archivist", "page", {}])
	if d.quests.get("bell", {}).get("state", "") == "done": out.append(["founder", "throw", {}])
	if d.quests.get("glass", {}).get("state", "") == "done": out.append(["glassblower", "breath", {}])
	if d.quests.get("ram", {}).get("state", "") == "done": out.append(["prover", "stand", {}])
	if d.quests.get("wire", {}).get("state", "") == "done": out.append(["wiredrawer", "past", {}])
	if d.quests.get("kilns", {}).get("state", "") == "done": out.append(["potter", "ground", {}])
	var g: Dictionary = d.get("guild", {})
	for id in Guild.IDS:
		var data = Guild.D(id)
		if not Guild.member(id): continue
		for n in range(1, Guild.rank() + 1): out.append([data.GIVER, "rank:%s:%d" % [id, n], {}])
		if g.get("met_gm", false): out.append([data.GM, "gm:" + id, {}])
	var l: Dictionary = d.get("lamps", {}) if d.get("lamps") is Dictionary else {}
	var nit: String = l.get("nit", "")
	if nit == "free" and noted("urchin", "nit:held"):
		out.append(["urchin", "nit:freed", {}])
		out.append(["gate_sergeant", "vouch", {}])
	elif nit in ["free", "held", "accused"]: out.append(["urchin", "nit:" + nit, {}])
	if l.get("told", false): out.append(["gate_sergeant", "stamp", {}])
	var h: Dictionary = d.get("hush", {}) if d.get("hush") is Dictionary else {}
	if h.get("seal", "") == "aldith": out.append(["gate_sergeant", "seal:asked", {}])
	if h.get("met", false): out.append(["osanna", "mill", {}])
	if h.get("end", "") != "":
		if h.get("seal", "") == "me": out.append(["gate_sergeant", "seal:me", {}])
		for id in ["wheel_master", "osanna"]: out.append([id, "hush:" + h.end, {}])
	return out


## Note what is new since the last time. A save from before this was kept is read whole, without dates or notices.
static func sync() -> void:
	var old := not Save.d.has("people")
	if old: Save.d.people = {}
	for f in facts():
		if not noted(f[0], f[1]): _note(f[0], f[1], f[2], old)
	# what comes and goes: being in a guild, and its cloak
	for id in Guild.IDS:
		var who: String = Guild.D(id).PORTER
		_turn(who, "join:" + id, "left:" + id, Guild.member(id), old)
		if Guild.member(id): _turn(who, "off:" + id, "on:" + id, Save.d.guild.get("cloak_off", false), old)


## Something with two sides, noted each time it changes (and not until it has first happened).
static func _turn(who: String, yes: String, no: String, now: bool, old: bool) -> void:
	var last := ""
	for e in entries(who):
		if e.k in [yes, no]: last = e.k
	if now and last != yes: _note(who, yes, {}, old)
	elif not now and last == yes: _note(who, no, {}, old)


## Something the save doesn't say by itself.
static func add(who: String, what: String) -> void:
	if not Save.d.has("people"): sync()
	if not noted(who, what): _note(who, what)


static func _note(who: String, what: String, more := {}, old := false) -> void:
	if not listed(who): return
	if not known(who): Save.d.people[who] = {"log": [], "new": false}
	var e := {"k": what, "at": -1.0 if old else float(Save.d.played)}
	for k in more:
		if str(more[k]) != "": e[k] = more[k]
	Save.d.people[who].log.append(e)
	if not old: Save.d.people[who].new = true


## Something said to you: if it is about someone who matters, it is remembered (their page tells it, once they have one).
static func hear(text: String) -> void:
	for k in PeopleData.HEARD:
		var h: Dictionary = PeopleData.HEARD[k]
		if heard(k) or not text.contains(T(h.line)): continue
		if not Save.d.has("heard"): Save.d.heard = []
		Save.d.heard.append(k)
		if known(h.about): Save.d.people[h.about].new = true


static func heard(k: String) -> bool: return Save.d.get("heard", []).has(k)


# ---------- what a page says ----------
static func npc(id: String) -> Dictionary: return Quests._npc(id)


## The people with a page, by where they stand in the book: [[title, [ids]], ...].
static func groups() -> Array:
	var out := []
	for g in PeopleData.GROUPS:
		var ids: Array = g[1].filter(known)
		if not ids.is_empty(): out.append([PeopleData.STRANGERS if _stranger(ids[0]) and ids.size() == 1 else g[0], ids])
	return out


## Someone of the Circle, while you know nothing of it.
static func _stranger(id: String) -> bool: return id == AshData.PORTER and not noted(id, "join:ash")


static func where(id: String) -> String: return T(PeopleData.WHERE_UNKNOWN if _stranger(id) else PeopleData.WHERE[id])


## When you first had dealings, or "" when it was before this was kept.
static func since(id: String) -> String:
	return hour(float(entries(id)[0].at))


static func hour(at: float) -> String:
	if at < 0: return ""
	var h := int(at / 3600) + 1
	return T("my first hour") if h == 1 else T("hour {n} of my journey").format({"n": h})


static func meets(id: String, need: String) -> bool:
	if need == "": return true
	if need.begins_with("done:"): return Save.d.quests.get(need.trim_prefix("done:"), {}).get("state", "") == "done"
	return noted(id, need)


## Who they are, as far as you know: your own words, and what they have told you about themselves.
static func who(id: String) -> Array:
	var out: Array = PeopleData.WHO[id].filter(func(w): return meets(id, w[0])).map(func(w): return T(w[1]))
	for k in PeopleData.HEARD:
		var h: Dictionary = PeopleData.HEARD[k]
		if h.about == id and h.from == id and heard(k): out.append(T(h.say))
	return out


## What others say of them: [[who, what], ...].
static func told(id: String) -> Array:
	return PeopleData.HEARD.keys().filter(func(k):
		var h: Dictionary = PeopleData.HEARD[k]
		return h.about == id and h.from != id and heard(k)).map(func(k): return [T(npc(PeopleData.HEARD[k].from).name), T(PeopleData.HEARD[k].say)])


## What they have taught you.
static func taught(id: String) -> Array:
	return PeopleData.TAUGHT.keys().filter(func(k): return noted(id, k)).map(func(k): return T(PeopleData.TAUGHT[k]).to_lower())


## The thread of what you have been through together: [{title, line, now: still to be done, quest or deed: its page}].
static func thread(id: String) -> Array:
	return entries(id).map(func(e): return _tell(e))


static func pending(id: String) -> Array: return thread(id).filter(func(x): return x.now)


static func _tell(e: Dictionary) -> Dictionary:
	var p: PackedStringArray = e.k.split(":")
	if p[0] == "q":
		var q := Quests.def(p[1])
		var st: Dictionary = Save.d.quests.get(p[1], {})
		var s: String = st.get("state", "")
		var got: Array = st.get("got", [])
		var line := T(PeopleData.QUEST_READY) if s == "ready" else T(PeopleData.QUESTS[p[1]][1 if s == "done" else 0]) \
			.format({"who": T(WorldData.ENEMIES[got[0]].name if not got.is_empty() else PeopleData.SOMEONE)})
		return {"title": T(q.name), "line": line, "now": s in ["active", "ready"], "quest": p[1]}
	if p[0] == "t":
		var t := Troubles.def(p[1])
		var said: String = t.thanks if p[2] == "done" else t.lost if p[2] == "lost" else t.memory.razed[0]
		var deed := ""
		for x in Save.d.deeds:
			if x.trouble == p[1]: deed = x.id
		var el := T(MagicData.ELEMENTS[e.el].name).to_lower() if e.has("el") and MagicData.ELEMENTS.has(e.el) else T("magic")
		return {"title": Troubles.cap(T(t.name)), "line": T(PeopleData.TROUBLE[p[2]]).format({"el": el, "said": T(said)}), "now": false, "deed": deed}
	var l: Array = PeopleData.LOG[e.k]
	if e.k == "errand":
		var step: String = "done" if Save.d.runes.get("proven", false) or Save.d.runes.get("can", false) else Save.d.runes.errand
		return {"title": T(l[0]), "line": T(PeopleData.ERRAND[step]), "now": step != "done"}
	return {"title": T(l[0]), "line": T(l[1]), "now": false}

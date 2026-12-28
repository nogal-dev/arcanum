class_name Rumours
## What you have heard is worth looking at (docs/rumores.md): learning a rumour, who told it, and finding out what there
## was. Everything is in RumourData. Kept in Save.d.rumours by id: {at: seconds played, v: the voices it came by
## ("talk:<zone>", "npc:<id>", "paper:<id>", "foe"), done: when it was settled, new: unread}, and Save.d.went: the zones
## you have set foot in.

static func T(s: String) -> String: return TranslationServer.translate(s)


static func _d() -> Dictionary:
	if not Save.d.get("rumours") is Dictionary: Save.d.rumours = {}
	return Save.d.rumours


static func def(id: String) -> Dictionary:
	for r in RumourData.RUMOURS: if r.id == id: return r
	return {}


static func paper(id: String) -> Dictionary:
	for p in RumourData.PAPERS: if p.id == id: return p
	return {}


static func rec(id: String) -> Dictionary: return _d().get(id, {})
static func known(id: String) -> bool: return _d().has(id)
static func unread() -> int: return _d().values().filter(func(r): return r.get("new", false)).size()
## The rumour that leads to a quest, if you heard one: its id.
static func of_quest(q: String) -> String:
	for r in RumourData.RUMOURS: if r.get("quest", "") == q and known(r.id): return r.id
	return ""


# ---------- what is true ----------
static func holds(cond: String) -> bool:
	if cond == "": return true
	return Array(cond.split("|")).any(_one)


static func _one(c: String) -> bool:
	var d := Save.d
	var x := c.get_slice(":", 1)
	match c.get_slice(":", 0):
		"q": return d.quests.get(x, {}).get("state", "") in ["active", "ready", "done"]
		"done": return d.quests.get(x, {}).get("state", "") == "done"
		"chest": return Chests.opened(x)
		"zone": return d.get("went", []).has(x) or d.zone == x
		"seal": return d.seals.has(x)
		"beast": return not Bestiary.rec(x).is_empty()
		"member": return Guild.member(x)
		"way": return d.get("ways", {}).has(x)
		"errand": return d.runes.get("errand", "") != "" or d.runes.get("can", false)
		"runes": return d.runes.get("can", false)
		"letter": return Smoke.letter() != ""
		"drop": return Drop.told() == x
		"hunt": return Hunts.end(x) != ""
		"rime": return RimeSecrets.holds(x)
		"first": return Thaw.state() == "done" and Thaw.end() == x
		"missing": return Missing.state() == "done" and Missing.end() == x
		"calma": return Calma.been()
		"basins": return Basins.open()
		"ivo": return Nest._of("ivo", "") != ""
		"gale": return GaleSecrets.holds(x)
		"porter": return Porter.how() != ""
		"stone": return AshSecrets.stone() == "taken"
		"orchard": return AshSecrets._of("been", false)
		"favour": return Favour.pick() != "" and not Favour.together()
		"together": return Favour.together()
		"workshops": return Workshops.open()
		"mill": return Hush.state() in ["down", "calm", "yard", "done"]
		"end": return Hush.end() == x
		"nit": return Lamps.state() == "done" and Lamps._d().nit == x
		"four": return Homes.rung_four()
		"works": return Colossus.works()
		"sill": return Sill.state() in ["laid", "done"] if x == "laid" else Sill.state() != ""
		"signe": return Signe.tag() or Signe.told() == "thora"
		"hill": return Save.d.get("hill") is Dictionary and (Save.d.hill.get("home", false) if x == "home" else Save.d.hill.get("clover", "") in ["below", "seen", "home"])
	return false


## What there was behind it, as far as you know; "" while you have not found out.
static func truth(id: String) -> String:
	var out := ""
	for t in def(id).truth: if holds(t[0]): out = t[1]
	return out


static func settled(id: String) -> bool: return truth(id) != ""
## Still news: nobody has told you, you have not found out by yourself, and it can be told already.
static func news(r: Dictionary) -> bool: return not known(r.id) and holds(r.get("when", "")) and not settled(r.id)


## The rumour two people can tell in this place ("inn": by the fire), or {}: the first that is news.
static func to_tell(place: String) -> Dictionary:
	for r in RumourData.RUMOURS: if not said_in(r, place).is_empty() and news(r): return r
	return {}


## What is said of it there: {key, lines}.
static func said_in(r: Dictionary, place: String) -> Dictionary:
	var talk: Dictionary = r.get("talk", {})
	if place != "inn": return talk.get(place, {})
	for z in ["inn", "capgate", "workshops", "hub"]: if talk.has(z): return talk[z]
	return {}


# ---------- learning ----------
static func learn(id: String, voice: String) -> void:
	var fresh := not known(id)
	if fresh: _d()[id] = {"at": float(Save.d.played), "v": [], "new": true}
	var r := rec(id)
	if r.v.has(voice): return
	r.v.append(voice)
	r.new = true
	if fresh and not settled(id):
		Run.slips.append({"head": T(RumourData.NEW), "text": T(def(id).note), "t": 0.0})
	Save.save()


## Something said to you by someone with a name.
static func hear(npc: String, text: String) -> void:
	for r in RumourData.RUMOURS:
		if r.get("say", {}).has(npc) and text.contains(T(r.say[npc])) and (known(r.id) or not settled(r.id)): learn(r.id, "npc:" + npc)


## What someone with a name has to tell you before anything else, or "".
static func line_from(npc: String) -> String:
	for r in RumourData.RUMOURS:
		if r.get("first", []).has(npc) and holds(r.get("when", "")) and not settled(r.id) and not rec(r.id).get("v", []).has("npc:" + npc): return r.say[npc]
	return ""


## An outlaw you let go pays you with what they know: their words, or "".
static func from_foe() -> String:
	for r in RumourData.RUMOURS:
		if r.has("foe") and news(r):
			learn(r.id, "foe")
			return T(r.foe)
	return ""


static func read_paper(id: String) -> void:
	var got: Array = Save.d.get("papers", [])
	if not got.has(id): got.append(id)
	Save.d.papers = got
	learn(paper(id).rumour, "paper:" + id)


static func enter(zone: String) -> void:
	if not Save.d.get("went") is Array: Save.d.went = []
	if not Save.d.went.has(zone): Save.d.went.append(zone)


## What you have found out since the last time (each time the game is saved). A quest tells it by itself; the rest, a slip.
static func sync() -> void:
	for id in _d():
		var r: Dictionary = _d()[id]
		if r.has("done") or def(id).is_empty() or not settled(id): continue
		r.done = float(Save.d.played)
		r.new = true
		if float(r.at) < float(Save.d.played) and not def(id).has("quest"): Run.slips.append({"head": T(RumourData.SETTLED), "text": T(def(id).title), "t": 0.0})


# ---------- what the book says ----------
static func open_ones() -> Array: return _by_time(false)
static func past() -> Array: return _by_time(true)
static func _by_time(is_done: bool) -> Array:
	var out := _d().keys().filter(func(id): return not def(id).is_empty() and settled(id) == is_done)
	out.sort_custom(func(a, b): return float(rec(a).at) > float(rec(b).at))
	return out


## One voice: [who told it and where, their words].
static func voice(id: String, v: String) -> Array:
	var r := def(id)
	var x := v.get_slice(":", 1)
	match v.get_slice(":", 0):
		"npc": return [T("Told by {name}").format({"name": T(Quests.giver_name(x))}), T(r.say[x])]
		"paper": return [T(paper(x).from), T(paper(x).text)]
		"foe": return [T(RumourData.VOICE.foe), T(r.foe)]
	var s := said_in(r, x)
	return [T(RumourData.VOICE[v]), T(s.lines[s.key])]


static func since(id: String) -> String: return People.hour(float(rec(id).at))

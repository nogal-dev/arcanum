class_name Karma
## Karma and reputation (karma 0.1; the numbers are in data/karma_data.gd).
## Karma (Save.d.karma) is what you are, from -100 to +100: it moves the moment you act knowingly, and shapes your magic
## and your grimoire. Reputation is what people know, per place: every deed leaves word (Save.d.word) where it happened,
## which spreads along the roads as you play, taking days per road, weaker the further it goes. Deeds in
## several places spread like several tides that join. Nobody far away knows what you did here until the word arrives.
## Word travels in days, road by road (KarmaData.ROAD_DAYS, or ROADS for a pair), faster the graver the deed.
## A place keeps two things (v0.63): fame, how much it knows of you, and opinion, what it thinks of it, as seen by its
## faction; good and bad never cancel out.

static func T(s: String) -> String: return TranslationServer.translate(s)


static func value() -> float: return float(Save.d.get("karma", 0.0))
static func light() -> float: return maxf(0, value()) / KarmaData.RANGE
static func dark() -> float: return maxf(0, -value()) / KarmaData.RANGE


static func shift(n: float) -> void:
	Save.d.karma = clampf(value() + n, -KarmaData.RANGE, KarmaData.RANGE)
	Hired.saw(n)


## Word of a deed, starting at zone: kind is "good" or "bad"; faction is whom it touched (word saved before v0.63
## has none: the folk of the roads).
## all: every faction takes it as done to its own (cruelty nobody welcomes, v0.65).
static func word(zone: String, kind: String, n: float, faction := KarmaData.FOLK, all := false) -> void:
	if n <= 0: return
	if not Save.d.has("word"): Save.d.word = []
	var w := {"z": zone, "k": kind, "n": snappedf(n, .1), "at": Save.d.played, "f": faction}
	if all: w.a = true
	Save.d.word.append(w)


## Your band: [lowest, name, description].
static func band() -> Array:
	for b in KarmaData.BANDS:
		if value() >= b[0]: return b
	return KarmaData.BANDS[-1]


# ---------- the roads word travels ----------
static var _paths := {}

## Days along one road.
static func road_days(a: String, b: String) -> float:
	return float(KarmaData.ROADS.get(a + ":" + b, KarmaData.ROADS.get(b + ":" + a, KarmaData.ROAD_DAYS)))


## From zone a: for every zone word can reach, [roads crossed, days on the way] by the quickest way (exits join zones).
static func paths(a: String) -> Dictionary:
	if not _paths.has(a):
		var best := {a: [0, 0.0]}
		var q := [a]
		while not q.is_empty():
			# the nearest still to settle, in days
			q.sort_custom(func(x, y): return best[x][1] < best[y][1])
			var z: String = q.pop_front()
			for x in WorldData.ZONES.get(z, {}).get("exits", []):
				var days: float = best[z][1] + road_days(z, x.to)
				if not best.has(x.to) or days < best[x.to][1]:
					best[x.to] = [best[z][0] + 1, days]
					q.append(x.to)
		_paths[a] = best
	return _paths[a]


## How many roads from a to b; -1 when b can't be reached.
static func roads(a: String, b: String) -> int: return paths(a).get(b, [-1, 0.0])[0]


## How fast word of this strength travels (1 = the usual pace).
static func speed(n: float) -> float: return clampf(n / KarmaData.GRAVE * 2, KarmaData.SPEED[0], KarmaData.SPEED[1])


## Seconds of play until word of strength n from zone a is fully known in b; -1 if it never gets there.
static func arrival(a: String, b: String, n: float) -> float:
	var p = paths(a).get(b)
	if p == null: return -1.0
	return p[1] * KarmaData.DAY / speed(n)


## How much of one deed's word has reached a zone by now.
static func reached(w: Dictionary, zone: String) -> float:
	var p = paths(w.z).get(zone)
	if p == null: return 0.0
	var age: float = Save.d.played - w.at
	# where it happened, at once; further away, it trickles in over the last half day before it has fully arrived
	var ramp := KarmaData.ARRIVING * KarmaData.DAY / speed(w.n)
	var arrived := 1.0 if p[0] == 0 else clampf((age - (arrival(w.z, zone, w.n) - ramp)) / ramp, 0, 1)
	return w.n * pow(KarmaData.FALLOFF, p[0]) * arrived


## How much of a kind of word has reached a zone by now, whoever it touched.
static func known(zone: String, kind: String) -> float:
	var sum := 0.0
	for w in Save.d.get("word", []):
		if w.k == kind: sum += reached(w, zone)
	return sum


## Whom a zone belongs to.
static func faction(zone: String) -> String: return WorldData.ZONES.get(zone, {}).get("faction", KarmaData.FOLK)


## How a faction takes what was done to another: 1 as its own, -1 the other way round, 0 not its business.
static func relation(of: String, to: String) -> float:
	if of == to: return 1.0
	return float(KarmaData.FACTIONS.get(of, {}).get(to, 0.0))


## What a zone knows of you: fame (all the word that has reached it) and the good and bad as it sees them.
## as: seen by another faction than the zone's (the outlaws camped in it, v0.65).
static func tally(zone: String, as_faction := "") -> Dictionary:
	var t := {"fame": 0.0, "good": 0.0, "bad": 0.0}
	var mine := as_faction if as_faction != "" else faction(zone)
	for w in Save.d.get("word", []):
		var n := reached(w, zone)
		if n <= 0: continue
		t.fame += n
		var r := 1.0 if w.get("a", false) else relation(mine, w.get("f", KarmaData.FOLK))
		if r == 0: continue
		# harm to its enemies pleases it, help to them makes it wary
		var kind: String = w.k if r > 0 else ("bad" if w.k == "good" else "good")
		t[kind] += n * absf(r)
	return t


## Good word minus bad word, in a zone, as it sees them.
static func standing(zone: String) -> float:
	var t := tally(zone)
	return t.good - t.bad


## What a zone thinks of what it knows, from -1 (only harm) to +1 (only good); 0 when it has no opinion.
static func opinion(zone: String, as_faction := "") -> float:
	var t := tally(zone, as_faction)
	return 0.0 if t.good + t.bad <= 0 else (t.good - t.bad) / (t.good + t.bad)


## How known you are in a zone: [lowest, id, name].
static func fame(zone: String) -> Array:
	var f: float = tally(zone).fame
	for st in KarmaData.FAME:
		if f >= st[0]: return st
	return KarmaData.FAME[-1]


## What a zone thinks of you: [lowest, id, name].
static func view(zone: String, as_faction := "") -> Array:
	var o := opinion(zone, as_faction)
	for st in KarmaData.OPINION:
		if o >= st[0]: return st
	return KarmaData.OPINION[-1]


## What a place does about you, from its fame and opinion: [fame id, stage id, what it means].
static func stage(zone: String) -> Array:
	var f: String = fame(zone)[1]
	if f == "unknown": return [f, KarmaData.UNKNOWN[0], KarmaData.UNKNOWN[1]]
	var g: Array = KarmaData.GRID[f][view(zone)[1]]
	return [f, g[0], g[1]]


## Thrown out of a place by its guards, until the next day (v0.64.1).
static func barred(zone: String) -> bool: return float(Save.d.get("barred", {}).get(zone, -1.0)) > Save.d.played


static func hostile(zone: String) -> bool: return stage(zone)[1] in KarmaData.HOSTILE
static func wary(zone: String) -> bool: return stage(zone)[1] in KarmaData.WARY


## What someone in this zone says about you, or "" when they have nothing to say about it (unknown).
static func remark(zone: String, npc: String) -> String:
	var id: String = stage(zone)[1]
	var lines: Array = (KarmaData.GUARD_LINES if npc == KarmaData.GUARD else KarmaData.LINES).get(id, [])
	if lines.is_empty(): return ""
	return T(lines[floori(Run.rand() * lines.size()) % lines.size()])

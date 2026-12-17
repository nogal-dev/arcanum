class_name Karma
## Karma and reputation (karma 0.1; the numbers are in data/karma_data.gd).
## Karma (Save.d.karma) is what you are, from -100 to +100: it moves the moment you act knowingly, and shapes your magic
## and your grimoire. Reputation is what people know, per place: every deed leaves word (Save.d.word) where it happened,
## which spreads along the roads as you play, taking days per road, weaker the further it goes. Deeds in
## several places spread like several tides that join. Nobody far away knows what you did here until the word arrives.
## Word travels in days, road by road (KarmaData.ROAD_DAYS, or ROADS for a pair), faster the graver the deed.

static func T(s: String) -> String: return TranslationServer.translate(s)


static func value() -> float: return float(Save.d.get("karma", 0.0))
static func light() -> float: return maxf(0, value()) / KarmaData.RANGE
static func dark() -> float: return maxf(0, -value()) / KarmaData.RANGE


static func shift(n: float) -> void:
	Save.d.karma = clampf(value() + n, -KarmaData.RANGE, KarmaData.RANGE)


## Word of a deed, starting at zone: kind is "good" or "bad".
static func word(zone: String, kind: String, n: float) -> void:
	if n <= 0: return
	if not Save.d.has("word"): Save.d.word = []
	Save.d.word.append({"z": zone, "k": kind, "n": snappedf(n, .1), "at": Save.d.played})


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


## How much of a kind of word has reached a zone by now.
static func known(zone: String, kind: String) -> float:
	var sum := 0.0
	for w in Save.d.get("word", []):
		if w.k != kind: continue
		var p = paths(w.z).get(zone)
		if p == null: continue
		var age: float = Save.d.played - w.at
		# where it happened, at once; further away, it trickles in over the last half day before it has fully arrived
		var ramp := KarmaData.ARRIVING * KarmaData.DAY / speed(w.n)
		var arrived := 1.0 if p[0] == 0 else clampf((age - (arrival(w.z, zone, w.n) - ramp)) / ramp, 0, 1)
		sum += w.n * pow(KarmaData.FALLOFF, p[0]) * arrived
	return sum


## Good word minus bad word, in a zone.
static func standing(zone: String) -> float: return known(zone, "good") - known(zone, "bad")


## What a place thinks of you: [lowest, id, name].
static func stage(zone: String) -> Array:
	var s := standing(zone)
	for st in KarmaData.STAGES:
		if s >= st[0]: return st
	return KarmaData.STAGES[-1]


static func hostile(zone: String) -> bool: return stage(zone)[1] in ["cold", "guards", "alarm"]


## What someone in this zone says about you, or "" when they have nothing to say about it (unknown).
static func remark(zone: String, npc: String) -> String:
	var id: String = stage(zone)[1]
	var lines: Array = (KarmaData.GUARD_LINES if npc == KarmaData.GUARD else KarmaData.LINES).get(id, [])
	if lines.is_empty(): return ""
	return T(lines[floori(Run.rand() * lines.size()) % lines.size()])

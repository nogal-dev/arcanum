class_name Karma
## Karma and reputation (karma 0.1; the numbers are in data/karma_data.gd).
## Karma (Save.d.karma) is what you are, from -100 to +100: it moves the moment you act knowingly, and shapes your magic
## and your grimoire. Reputation is what people know, per place: every deed leaves word (Save.d.word) where it happened,
## which spreads along the roads as you play, one road per KarmaData.HOP seconds, weaker the further it goes. Deeds in
## several places spread like several tides that join. Nobody far away knows what you did here until the word arrives.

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
static var _dist := {}

## How many roads from a to b (exits join zones); -1 when b can't be reached.
static func roads(a: String, b: String) -> int:
	if not _dist.has(a):
		var seen := {a: 0}
		var q := [a]
		while not q.is_empty():
			var z: String = q.pop_front()
			for x in WorldData.ZONES.get(z, {}).get("exits", []):
				if not seen.has(x.to):
					seen[x.to] = seen[z] + 1
					q.append(x.to)
		_dist[a] = seen
	return _dist[a].get(b, -1)


## How much of a kind of word has reached a zone by now.
static func known(zone: String, kind: String) -> float:
	var sum := 0.0
	for w in Save.d.get("word", []):
		if w.k != kind: continue
		var d := roads(w.z, zone)
		if d < 0: continue
		var age: float = Save.d.played - w.at
		# where it happened, at once; one road further, it arrives over the next HOP seconds, and so on
		var arrived := 1.0 if d == 0 else clampf((age - (d - 1) * KarmaData.HOP) / KarmaData.HOP, 0, 1)
		sum += w.n * pow(KarmaData.FALLOFF, d) * arrived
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

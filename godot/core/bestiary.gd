class_name Bestiary
## What your mage knows of each creature (docs/bestiary.md). A page fills in by living it: seeing the creature, taking
## its magic, dodging or blocking it, defeating it. Each of its attacks is read little by little; once you understand
## one, you see it coming (world/foretell.gd), and understanding the whole creature teaches its magic, once.
## Kept in Save.d.beasts by the creature's id: {at: place you met it, n: defeated, elite, lv: highest level defeated,
## atk: {"fire:orb": points}, facts: [], lost: times it beat you, new: something unread, done: understood}.

enum { UNKNOWN, GLIMPSED, FACED, UNDERSTOOD }

## The last creature whose magic hurt you, for "it has beaten you".
static var last_foe := ""


static func T(s: String) -> String: return TranslationServer.translate(s)
static func has(id: String) -> bool: return BestiaryData.NOTES.has(id)
static func def_of(id: String) -> Dictionary: return Bandits.kind(id)
static func rec(id: String) -> Dictionary: return Save.d.beasts.get(id, {})
## What you know of its size (SizeData): 0 nothing, 1 by eye, 2 how tall and wide, 3 all of it. Of those there is only one of, one is enough.
static func sized(id: String) -> int:
	var n := downed(id)
	if n <= 0: return 0
	var k := know(id)
	return 3 if rec(id).get("done", false) or n >= k.n else 2 if n >= k.size else 1


# ---------- what it takes (v0.218) ----------
## Of those there is only one of, ever: masters, guardians, hunts and the sips.
static func only(id: String) -> bool: return tier(id) == "boss" or BestiaryData.ONCE.has(id) or BestiaryData.HUNTED.has(id)
static func know(id: String) -> Dictionary: return BestiaryData.ONLY if only(id) else BestiaryData.KNOW[BestiaryData.LIVES.get(id, 3)]
static func need(id: String) -> int: return know(id).bar
## Beaten, and outlaws who gave up.
static func downed(id: String) -> int: return int(rec(id).get("n", 0)) + int(rec(id).get("held", 0))
## Have you beaten one that never touched you? Nobody asks it of those you meet only once.
static func clean(id: String) -> bool: return only(id) or rec(id).get("clean", false)
## Something more to say of them, after so many.
static func worn(id: String) -> bool: return BestiaryData.WORN.has(id) and downed(id) >= know(id).worn


## "boss" for the masters and guardians, "elite" for a camp's chief (always one), else "normal".
static func tier(id: String) -> String:
	return "boss" if BestiaryData.GUARDIANS.has(id) or BestiaryData.MASTERS.has(id) or id == "gulp" else "elite" if id == "chief" or BestiaryData.HUNTED.has(id) else "normal"


# ---------- places ----------
## A zone's place in the book: a dungeon's floors are one place.
static func place_of(zone: String) -> String:
	for d in WorldData.DUNGEONS:
		if zone.begins_with(d.key): return d.key
	return zone


static func place_name(p: String) -> String:
	if p == BestiaryData.OUTLAWS: return T("Outlaws")
	for d in WorldData.DUNGEONS:
		if d.key == p: return T(d.name)
	return T(WorldData.ZONES[p].name)


static var _natives := {}
## Every creature that lives in a place, in the order you come to them, its boss last.
static func natives(p: String) -> Array:
	if _natives.has(p): return _natives[p]
	var out := []
	var bosses := []
	if p == BestiaryData.OUTLAWS: out = BanditData.KINDS.keys()
	else:
		for z in WorldData.ZONES:
			if place_of(z) != p or BestiaryData.CLOSED.has(z): continue
			var def: Dictionary = WorldData.ZONES[z]
			var sp: Array = def.get("spawns", [])
			for i in sp.size():
				# (a pack that is an outlaw camp)
				if BanditData.CAMPS.has(z) and BanditData.CAMPS[z].pack == i: continue
				for t in sp[i].types:
					if not out.has(t): out.append(t)
			if def.get("boss"): bosses.append(def.boss.type)
		out += BestiaryData.ALSO.get(p, []) + bosses
	_natives[p] = out
	return out


## Where a creature's page goes when nothing says where you met it.
static func home(id: String) -> String:
	if BanditData.KINDS.has(id): return BestiaryData.OUTLAWS
	for z in WorldData.ZONES:
		if natives(place_of(z)).has(id): return place_of(z)
	return "hub"


static func enter(zone: String) -> void:
	last_foe = ""
	var p := place_of(zone)
	if not natives(p).is_empty() and not Save.d.been.has(p): Save.d.been.append(p)


## Saves from before the bestiary: the masters whose seal you have and the guardians your quests remember.
static func adopt() -> void:
	var ids := []
	for s in Save.d.seals:
		if WorldData.SEALS.has(s): ids.append(WorldData.SEALS[s].boss)
	for q in Save.d.quests.values():
		if q is Dictionary: ids += q.get("got", [])
	# (until v0.218 every bar was ten points: what was learnt then counts for as much of the new ones, and what was understood stays so)
	for id in Save.d.beasts:
		var r: Dictionary = Save.d.beasts[id]
		if int(r.get("v", 1)) >= 2: continue
		for k in r.atk: r.atk[k] = mini(need(id), ceili(float(r.atk[k]) * need(id) / 10.0))
		r.v = 2
	for id in ids:
		if not has(id) or Save.d.beasts.has(id): continue
		var p := home(id)
		_open(id, p).n = 1
		if not Save.d.been.has(p): Save.d.been.append(p)
	# (the lamps' quest, ended before its creatures had pages)
	if Save.d.get("lamps", {}).get("state", "") == "done": complete_once()


## A page finished whatever you had learnt: there won't be another of its kind. True when there was something to add.
static func complete(id: String) -> bool:
	if rec(id).get("done", false): return false
	var r: Dictionary = rec(id) if Save.d.beasts.has(id) else _open(id, home(id))
	r.n = maxi(1, int(r.n))
	r.lv = maxi(r.lv, int(Rules.zone_levels(home(id))[1]) + 1)
	for a in attacks(id): r.atk[key(id, a.el, a.form)] = need(id)
	r.facts = BestiaryData.FACTS.get(id, []).map(func(f): return f[0])
	r.done = true
	r.new = true
	if not Save.d.been.has(r.at): Save.d.been.append(r.at)
	return true


## The quest of the creatures of a single night is over: their pages are complete. True when there was something to add.
static func complete_once() -> bool:
	var any := false
	for id in BestiaryData.ONCE:
		if rec(id).get("done", false): continue
		any = true
		var r: Dictionary = rec(id) if Save.d.beasts.has(id) else _open(id, home(id))
		if r.n < 1: r.n = 1 if id == "gulp" else LampData.WAVES[0] + LampData.WAVES[1]
		if r.lv < 1: r.lv = Lamps.foe_level(id == "gulp")
		for a in attacks(id): r.atk[key(id, a.el, a.form)] = need(id)
		r.facts = BestiaryData.FACTS[id].map(func(f): return f[0])
		r.done = true
		r.new = true
		if not Save.d.been.has(r.at): Save.d.been.append(r.at)
	return any


# ---------- what a page knows ----------
## Its attacks, each once (a boss repeats some to use them more often).
static func attacks(id: String) -> Array:
	var out := []
	# (the Archivist and the Stoneheart fight their own way in their halls; the Stoneheart's stomps are a nova)
	var all: Array = MasterData.ATTACKS if id == "archivist" else HeartData.ATTACKS + [{"el": "earth", "form": "nova", "range": 150}] if id == "stoneheart" else def_of(id).attacks
	for a in all:
		if not out.any(func(o): return key(id, o.el, o.form) == key(id, a.el, a.form)): out.append(a)
	return out


## An attack's name in a page. A cultist's magic changes with its camp and a sip's with its light: only the form counts.
static func key(id: String, el: String, form: String) -> String: return ("" if BestiaryData.CHANGING.has(id) else el) + ":" + form
static func points(id: String, el: String, form: String) -> int: return int(rec(id).get("atk", {}).get(key(id, el, form), 0))
static func reads(id: String, el: String, form: String) -> bool: return points(id, el, form) >= need(id)
static func beaten(id: String) -> int: return int(rec(id).get("n", 0))


static func stage(id: String) -> int:
	var r := rec(id)
	if r.is_empty(): return UNKNOWN
	if r.done: return UNDERSTOOD
	return FACED if r.n > 0 or not r.atk.is_empty() else GLIMPSED


static func unread() -> int: return Save.d.beasts.values().filter(func(r): return r.new).size()


static func _open(id: String, place: String) -> Dictionary:
	Save.d.beasts[id] = {"at": place, "n": 0, "elite": 0, "lv": 0, "atk": {}, "facts": [], "lost": 0, "new": true, "done": false, "v": 2}
	return Save.d.beasts[id]


# ---------- living it ----------
## You have it in sight.
static func met(id: String, at := Vector2.INF) -> Dictionary:
	if Save.d.beasts.has(id): return Save.d.beasts[id]
	if at != Vector2.INF: Run.txt(at.x, at.y - 34, "New page", BestiaryData.INK)
	return _open(id, BestiaryData.OUTLAWS if BanditData.KINDS.has(id) else place_of(Save.d.zone))


## One of its attacks reached you, or you dodged or blocked it: pts toward understanding it.
static func faced(id: String, el: String, form, pts: int) -> void:
	if form == null or not has(id): return
	var r := met(id)
	var k := key(id, el, String(form))
	if not attacks(id).any(func(a): return key(id, a.el, a.form) == k): return
	if BestiaryData.CHANGING.has(id): r.el = el
	Dress.faced(id, r)
	var was := int(r.atk.get(k, 0))
	if was >= need(id): return
	r.atk[k] = mini(need(id), was + pts)
	if was == 0: r.new = true
	if r.atk[k] >= need(id):
		r.new = true
		Run.txt(Run.P.x, Run.P.y - 44, "Attack understood", BestiaryData.GOLD, true)
		_check(id)


static func fell(e: Enemy) -> void:
	var id: String = e.def.id
	if not has(id): return
	var r := met(id)
	var was := sized(id)
	r.n = int(r.n) + 1
	if e.has_meta("held"): r.held = maxi(0, int(r.get("held", 0)) - 1)      # (you had seen this one up close already)
	if r.n == 1 or sized(id) != was: r.new = true
	if e.tier == "elite" and tier(id) == "normal":
		r.elite = int(r.elite) + 1
		if r.elite == 1: r.new = true
	r.lv = maxi(int(r.lv), e.lvl)
	_unhurt(e)
	if not only(id) and BestiaryData.WORN.has(id) and downed(id) == know(id).worn:
		r.new = true
		Run.txt(Run.P.x, Run.P.y - 60, "A new note", BestiaryData.INK)
	_check(id)


## An outlaw who gives up stands still as well: how tall they are can be seen (SizeData), though it is no victory more.
static func gave_up(e: Enemy) -> void:
	if not has(e.def.id): return
	var r := met(e.def.id)
	var was := sized(e.def.id)
	r.held = int(r.get("held", 0)) + 1
	if sized(e.def.id) != was: r.new = true
	_unhurt(e)
	_check(e.def.id)


## Its blow got to you: this one no longer counts as beaten without a scratch. Whoever cast it is in the blow, or is the nearest of its kind.
static func touched(from: Dictionary) -> void:
	var by = from.get("by", from.get("owner"))
	if not (is_instance_valid(by) and by is Enemy):
		by = null
		var who := String(from.get("who", ""))
		if who == "": return
		for e: Enemy in Run.E:
			if e.def.id == who and (by == null or e.position.distance_to(Run.P.position) < by.position.distance_to(Run.P.position)): by = e
	if by != null: by.touched = true


## Beaten, or given up, having gone for you and never touched you: what you know by heart (the owner's idea).
static func _unhurt(e: Enemy) -> void:
	var id: String = e.def.id
	if only(id) or clean(id) or e.touched or not e.tried(): return
	rec(id).clean = true
	rec(id).new = true
	Run.txt(Run.P.x, Run.P.y - 44, "Not a scratch", BestiaryData.GOLD, true)


## You fell: whoever hurt you last is remembered for it.
static func lost() -> void:
	if Save.d.beasts.has(last_foe): Save.d.beasts[last_foe].lost = int(Save.d.beasts[last_foe].lost) + 1
	last_foe = ""


## Your magic on one of the dungeon masters: what it shows about them is written down (BestiaryData.FACTS).
static func struck(e: Enemy, el: String) -> void:
	if Forge.is_mother(e): _fact(e, Forge.temper())
	elif DeepHeart.is_it(e): _fact(e, "wide" if DeepHeart.w.wide > 0 else "open" if DeepHeart.open(e) else "shut")
	elif ArchiveMaster.is_it(e):
		if ArchiveMaster.hidden(): _fact(e, "conducts" if el == "lightning" and ArchiveMaster.hall().ice <= 0 else "under")
		elif ArchiveMaster.stranded(): _fact(e, "stranded")
	elif Lamps.is_sip(e):
		if e.drinking >= 0: _fact(e, "drinking")
		elif e.def.id == "gulp": _fact(e, "shut")


static func _fact(e: Enemy, f: String) -> void:
	var r := met(e.def.id)
	if r.facts.has(f): return
	r.facts.append(f)
	r.new = true


## What it is called: two of them turn out to have a name.
static func name_of(id: String) -> String:
	return WitchWords.NAME if id == WitchData.WHO and Witch.named() else NestWords.NAME if id == NestData.WHO and Nest.named() else def_of(id).name


## Every attack understood, beaten as many times as it asks and once without a scratch: the creature is understood, and its magic teaches you, once.
static func _check(id: String) -> void:
	var r := rec(id)
	if r.done or downed(id) < know(id).n or not clean(id) or attacks(id).any(func(a): return not reads(id, a.el, a.form)): return
	r.done = true
	r.new = true
	Sound.play("learn")
	var got := lessons(id)
	var name := T(name_of(id))
	if got.is_empty() or gain_of(id) <= 0: Run.toast(T("You understand {name}.").format({"name": name}), BestiaryData.GOLD)
	else: Run.toast(T("You understand {name}, and its magic: {what}.").format({"name": name, "what": names_of(got)}), BestiaryData.GOLD)
	for kind in [true, false]:
		var ids := got.filter(func(x): return Magic.is_el(x) == kind)
		for x in ids: _teach(x, gain_of(id) / ids.size() * (BestiaryData.LIKE if attacks(id).any(func(a): return a.get("like", "") == x) else 1.0))
	Save.save()


## The elements and forms its magic is made of.
static func lessons(id: String) -> Array:
	var out := []
	for a in attacks(id):
		if a.el == "": continue
		for x in [rec(id).get("el", a.el), a.form, a.get("like", "")]:
			if not out.has(x) and Magic.ALL_IDS.has(x): out.append(x)
	return out


## The form a blow of its body is like, if it is like one ("like" in its attack): no magic, so it teaches BestiaryData.LIKE of it.
static func like(id: String, form: String) -> String:
	if id == "" or not form in BestiaryData.BLOWS: return ""
	for a in def_of(id).get("attacks", []): if a.form == form and a.has("like"): return a.like
	return ""


## "fire, earth and orb"
static func names_of(ids: Array) -> String:
	var ns := ids.map(func(x): return T(Magic.def(x).name).to_lower())
	var last: String = ns.pop_back()
	return last if ns.is_empty() else T("{a} and {b}").format({"a": ", ".join(ns), "b": last})


static func gain_of(id: String) -> float:
	return 0.0 if BestiaryData.MASTERS.has(id) or BestiaryData.ONCE.has(id) else BestiaryData.GAIN_GUARDIAN if BestiaryData.GUARDIANS.has(id) else float(know(id).gain)


## Derived magic you haven't opened stops at the same level as when you face it (Combat.learn_by_facing).
static func _teach(id: String, n: float) -> void:
	Rules.reveal(id)
	if Magic.def(id).kind == "derived" and not Rules.unlocked(id): n = minf(n, Rules.xp_for_level(id, Combat.FACING_CAP) - Save.d.xp[id])
	if n > 0: Rules.gain(id, n)


## (F1) Every page of the place you are in, and the outlaws': "near" one victory short of understood, "done" or "worn" past that.
static func rehearse(how: String) -> void:
	var p := place_of(Save.d.zone)
	for id in natives(p) + natives(BestiaryData.OUTLAWS):
		if not has(id) or only(id): continue
		Save.d.beasts.erase(id)
		var r := _open(id, BestiaryData.OUTLAWS if BanditData.KINDS.has(id) else p)
		for a in attacks(id): r.atk[key(id, a.el, a.form)] = need(id)
		r.merge({"n": int(know(id).n) - 1 if how == "near" else int(know(id).worn) if how == "worn" else int(know(id).n), "clean": true, "done": how != "near", "lv": Rules.zone_levels(Save.d.zone)[1]}, true)
	if not Save.d.been.has(p): Save.d.been.append(p)

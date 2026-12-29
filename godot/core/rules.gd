extends Node
## The rules over the save (the browser's state.ts): mastery levels and unlocks, choices and milestones, arcane insight,
## the character's numbers, races, infusion, spell modifiers and the world level. Pure functions over Save.d and the
## data tables, plus gain() and gain_char_xp(), which change the save and announce what they open.

# ---------- mastery levels ----------
## Mastery needed to reach each level. Every level costs at least 60, so the first ones take real time; then the
## growing curve takes over. Forms train from every element, so their curve is flatter but longer.
static func _curve(growth: float) -> Array:
	var c := [0.0]
	for L in 60: c.append(c[L] + maxf(60.0, 25.0 * pow(growth, L)))
	return c

var EL_CUM := _curve(1.22)
var FORM_CUM := _curve(1.15)

func cum_of(id: String) -> Array: return EL_CUM if Magic.is_el(id) else FORM_CUM


func level_of(id: String) -> int:
	var xp: float = Save.d.xp[id]
	var c = _lvl.get(id)
	if c != null and c[0] == xp: return c[1]
	var CUM := cum_of(id)
	var L := 0
	while L < Magic.deep_max(id) and CUM[L + 1] <= xp: L += 1
	# a level changed: everything worked out from levels is stale
	if c == null or c[1] != L: _memo.clear()
	_lvl[id] = [xp, L]
	return L


# ---------- caches ----------
## The rules are asked hundreds of times a frame (every hit asks about milestones), so their answers are kept until
## something they depend on changes: a level (level_of notices; change xp by hand only with invalidate()), or the save's picks, tree, seals, race, slots or
## seen magic (tick() notices once a frame; reveal() and invalidate() at once).
var _lvl := {}
var _memo := {}
var _sig := []
var _save = null


## Forget every kept answer (after changing the save by hand: tests, loading, choosing in the book).
func invalidate() -> void:
	_memo.clear()
	_lvl.clear()


## Once a frame, before anything asks: has the save changed under the kept answers?
func tick() -> void:
	var d := Save.d
	if not is_same(d, _save):
		_save = d
		invalidate()
	var sig := [d.picks.hash(), d.nodes.hash(), d.seals.hash(), d.seen.hash(), d.lvl, d.get("race", ""),
		d.get("off", []).hash(), d.slots.hash()]
	if sig != _sig:
		_sig = sig
		_memo.clear()


## 0..1 progress toward the next level.
func progress_of(id: String) -> float:
	var L := level_of(id)
	var CUM := cum_of(id)
	if L >= Magic.deep_max(id): return 1.0
	return (Save.d.xp[id] - CUM[L]) / (CUM[L + 1] - CUM[L])


func xp_for_level(id: String, L: int) -> float: return cum_of(id)[L]

## A derived element or form also needs this much understanding of its own: more than a boss alone can teach.
const DERIVED_OWN := 3


func unlocked(id: String) -> bool:
	var mk := "u:" + id
	var v = _memo.get(mk)
	if v == null:
		v = _raw_unlocked(id)
		_memo[mk] = v
	return v


func _raw_unlocked(id: String) -> bool:
	var dd := Magic.def(id)
	if Magic.is_el(id):
		if dd.kind in ["base", "late"]: return level_of(id) >= 1
	else:
		if dd.kind == "start": return true
		if dd.kind == "base": return level_of(id) >= MagicData.FORM_FIRST
	if not (Save.d.seen.has(id) and level_of(id) >= DERIVED_OWN): return false
	for p in dd.parents:
		if not (unlocked(p) and level_of(p) >= MagicData.DERIVED_NEED): return false
	return true


func has_level(id: String, L: int) -> bool: return unlocked(id) and level_of(id) >= L

# ---------- what the spellbook shows ----------
## Base elements and the starting forms are always shown; derived ones appear once seen or understood.
func visible(id: String) -> bool:
	return not Magic.def(id).kind in ["derived", "late"] or unlocked(id) or Save.d.seen.has(id)


func reveal(id: String) -> void:
	if Save.d.seen.has(id): return
	Save.d.seen.append(id)
	_memo.clear()
	if Magic.def(id).kind == "derived" and not unlocked(id):
		Run.toast(tr("You glimpsed {name}. It now appears in your spellbook.").format({"name": tr(Magic.def(id).name)}), Magic.color(id))

# ---------- arcane insight ----------
const INSIGHT_STEP := 5

func total_mastery() -> int:
	var t := 0
	for id in Magic.ALL_IDS:
		if unlocked(id) and not id in MagicData.LATE: t += level_of(id)
	return t


func insight_level() -> int:
	var mk := "insight"
	var v = _memo.get(mk)
	if v == null:
		v = _raw_insight_level()
		_memo[mk] = v
	return v


func _raw_insight_level() -> int: return total_mastery() / INSIGHT_STEP

## The small reward of each insight level, cycling: sight, damage, mana regeneration, cooldown recovery.
const INSIGHT_CYCLE := [
	{"key": "sight", "v": 1, "label": "+1 level of sight in every tree"},
	{"key": "dmg", "v": .04, "label": "+4% damage with all magic"},
	{"key": "manaRegen", "v": .08, "label": "+8% mana regeneration"},
	{"key": "cdr", "v": .03, "label": "+3% cooldown recovery"},
]

func insight_reward(n: int) -> Dictionary: return INSIGHT_CYCLE[n % 4]


func insight_bonus(key: String) -> float:
	var mk := "i:" + key
	var v = _memo.get(mk)
	if v == null:
		v = _raw_insight_bonus(key)
		_memo[mk] = v
	return v


func _raw_insight_bonus(key: String) -> float:
	var v := 0.0
	for n in range(1, insight_level() + 1):
		var r := insight_reward(n)
		if r.key == key: v += r.v
	return v


func _base_at(L: int) -> bool:
	for e in MagicData.BASE_ELS:
		if not (unlocked(e) and level_of(e) >= L): return false
	return true


## One-time rewards for breadth of understanding.
var LANDMARKS := [
	{"id": "sense", "name": "Elemental sense", "desc": "Statuses you apply last 25% longer.", "req": "All four base elements at mastery 1", "test": func(): return _base_at(1)},
	{"id": "shape", "name": "Shapecraft", "desc": "Every spell recovers 10% faster.", "req": "Orb, nova and lance at mastery 10",
		"test": func(): return ["orb", "nova", "lance"].all(func(f): return unlocked(f) and level_of(f) >= 10)},
	{"id": "synth", "name": "Synthesis", "desc": "Derived elements and forms are learned 25% faster.", "req": "Open your first derived element",
		"test": func(): return MagicData.ELS.any(func(e): return Magic.def(e).kind == "derived" and unlocked(e))},
	{"id": "harmony", "name": "Harmony", "desc": "Combos deal 30% more damage and give back 5 mana.", "req": "All four base elements at mastery 10", "test": func(): return _base_at(10)},
	{"id": "converge", "name": "Convergence", "desc": "Every sixth spell also carries a random other base element, so a single spell can set off a combo.",
		"req": "All four base elements at mastery 20", "test": func(): return _base_at(20)},
]

func landmark(id: String) -> bool:
	var mk := "l:" + id
	var v = _memo.get(mk)
	if v == null:
		v = _raw_landmark(id)
		_memo[mk] = v
	return v


func _raw_landmark(id: String) -> bool:
	for l in LANDMARKS:
		if l.id == id: return l.test.call()
	return false


## How many levels beyond your current mastery you can see.
func sight() -> float: return 1 + insight_bonus("sight") + char_stat("sight")
func seen_up_to(id: String) -> float: return level_of(id) + sight()

# ---------- milestones and choices ----------
## Where each milestone option lives: "id.name" -> [level, option index].
var _mile_at := {}

func _ready() -> void:
	for id in Magic.ALL_IDS:
		for m in Magic.def(id).miles:
			var opts := Magic.mile_opts(m)
			for i in opts.size(): _mile_at["%s.%s" % [id, opts[i][0]]] = [int(m[0]), i]


## 'locked', 'avail', 'pick', 'deep' or 'later'.
func _state_of(key: String, id: String, L: int, i: int, single: bool) -> String:
	if not has_level(id, L): return "locked"
	if single: return "pick"
	var p = Save.d.picks.get(key)
	if p == null: return "avail"
	if int(p) == i: return "pick"
	return "deep" if level_of(id) >= L + MagicData.DEEP else "later"


## State of option i of the small choice at level L.
func opt_state(id: String, L: int, i: int) -> String: return _state_of("%s:%d" % [id, L], id, L, i, false)


## State of option i of the milestone at level L.
func mile_state(id: String, L: int, i: int) -> String:
	for m in Magic.def(id).miles:
		if int(m[0]) == L: return _state_of("%s:m%d" % [id, L], id, L, i, m.size() != 6)
	return "locked"


func _is_on(s: String) -> bool: return s == "pick" or s == "deep"


## Is the named milestone option active? When both options of a pair are active they merge. (M() in the browser.)
func mile(id: String, name: String) -> bool:
	var mk := "m:" + id + "." + name
	var v = _memo.get(mk)
	if v == null:
		v = _raw_mile(id, name)
		_memo[mk] = v
	return v


func _raw_mile(id: String, name: String) -> bool:
	var at = _mile_at.get("%s.%s" % [id, name])
	return at != null and _is_on(mile_state(id, at[0], at[1]))


## Are both options of the milestone at level L active (the merged version)?
func merged(id: String, L: int) -> bool:
	var mk := "g:%s%d" % [id, L]
	var v = _memo.get(mk)
	if v == null:
		v = _raw_merged(id, L)
		_memo[mk] = v
	return v


func _raw_merged(id: String, L: int) -> bool: return _is_on(mile_state(id, L, 0)) and _is_on(mile_state(id, L, 1))
func opt_on(id: String, L: int, i: int) -> bool:
	var mk := "o:%s%d.%d" % [id, L, i]
	var v = _memo.get(mk)
	if v == null:
		v = _raw_opt_on(id, L, i)
		_memo[mk] = v
	return v


func _raw_opt_on(id: String, L: int, i: int) -> bool: return _is_on(opt_state(id, L, i))


func pending(id: String) -> int:
	if not unlocked(id): return 0
	var n := 0
	for L in Magic.choice_levels(id):
		if opt_state(id, L, 0) == "avail": n += 1
	for m in Magic.def(id).miles:
		if mile_state(id, int(m[0]), 0) == "avail": n += 1
	return n


func total_pending() -> int:
	var n := 0
	for id in Magic.ALL_IDS: if not id in MagicData.LATE: n += pending(id)      # (they have no page in the book yet)
	return n

# ---------- character ----------
## Your race's numbers (see race_data.gd).
func race_fx(k: String) -> float:
	var mk := "r:" + k
	var v = _memo.get(mk)
	if v == null:
		v = _raw_race_fx(k)
		_memo[mk] = v
	return v


func _raw_race_fx(k: String) -> float:
	var r: Dictionary = RaceData.RACES.get(Save.d.get("race", "human"), RaceData.RACES.human)
	return r.fx.get(k, 0.0)


func char_stat(k: String) -> float:
	var mk := "c:" + k
	var v = _memo.get(mk)
	if v == null:
		v = _raw_char_stat(k)
		_memo[mk] = v
	return v


func _raw_char_stat(k: String) -> float:
	var v := 0.0
	for n in WorldData.CHAR_NODES:
		if Save.d.nodes.has(n.id): v += n.fx.get(k, 0.0)
	return v


func char_need(L: int) -> int: return roundi(60 * pow(1.4, L - 1))
func points_free() -> int: return (Save.d.lvl - 1) - Save.d.nodes.size()
func max_hp() -> int: return roundi((100 + 12 * (Save.d.lvl - 1) + char_stat("hp")) * (1 + char_stat("hpPct") + race_fx("hpPct")))
func max_mana() -> float: return 60 + 4 * (Save.d.lvl - 1) + char_stat("mana")


func gain_char_xp(n: float) -> void:
	Save.d.cxp += roundi(n * (1 + char_stat("xp") + race_fx("charXp")) * rested_mult())
	while Save.d.cxp >= char_need(Save.d.lvl):
		Save.d.cxp -= char_need(Save.d.lvl)
		Save.d.lvl += 1
		Sound.play("level")
		Run.toast(tr("Level {n}. You have a point to spend in the character tree (C).").format({"n": Save.d.lvl}), Color("#ffd76a"))

# ---------- away bonus ----------
## Every 6 minutes away gives 1 minute of doubled mastery and experience while you play, up to 30 minutes.
const RESTED_CAP := 30 * 60

func apply_away() -> void:
	if not Save.d.lastSeen: return
	var away: float = (Time.get_unix_time_from_system() * 1000 - Save.d.lastSeen) / 1000.0
	if away < 10 * 60: return
	var before: float = Save.d.rested
	Save.d.rested = minf(RESTED_CAP, Save.d.rested + away / 6)
	if roundi((Save.d.rested - before) / 60) > 0:
		Run.toast(tr("You return rested: double mastery and experience for {m} minutes of adventuring.").format({"m": roundi(Save.d.rested / 60)}), Color("#9fe6b8"))


func rested_mult() -> float: return 2.0 if Save.d.rested > 0 else 1.0

# ---------- mastery gain ----------
var _opened := {}
var _earned := {}

func reset_announced() -> void:
	_opened.clear()
	_earned.clear()
	for id in Magic.ALL_IDS:
		if Magic.def(id).kind == "derived" and unlocked(id): _opened[id] = true
	for l in LANDMARKS:
		if l.test.call(): _earned[l.id] = true


func gain(id: String, amount: float, spill := true) -> void:
	var before := level_of(id)
	var was_open := unlocked(id)
	var dd := Magic.def(id)
	var synth := .25 if dd.kind == "derived" and landmark("synth") else 0.0
	var insight_before := insight_level()
	# race: elves open new magic faster; dwarves grow faster in deep mastery
	var kin := (race_fx("learnNew") if not was_open else 0.0) + (race_fx("deep") if before >= Magic.base_max(id) else 0.0)
	Save.d.xp[id] = minf(cum_of(id)[Magic.deep_max(id)], Save.d.xp[id] + amount * (1 + char_stat("learn") + synth + kin) * rested_mult())
	# Practice only feeds a derived element or form once you have seen it and know what it is made of.
	if spill:
		for n in MagicData.NEIGH[id]:
			if Magic.def(n).kind != "derived" or Save.d.seen.has(n): gain(n, amount * MagicData.SPILL, false)
	var after := level_of(id)
	if after <= before: return
	var c := Magic.color(id)
	var nm: String = tr(dd.name)
	if not was_open and unlocked(id):
		Sound.play("learn")
		Run.toast(tr("You can now cast {name}.").format({"name": nm}), c)
	elif unlocked(id):
		var m = null
		for x in dd.miles:
			if int(x[0]) == after: m = x
		if m != null:
			if m.size() == 6: Run.toast(tr("{name} mastery {n}: choose {a} or {b} in the spellbook (T).").format({"name": nm, "n": after, "a": tr(m[1]), "b": tr(m[3])}), c)
			else: Run.toast(tr("{name} mastery {n}: {a} unlocked.").format({"name": nm, "n": after, "a": tr(m[1])}), c)
		elif after <= Magic.base_max(id) and pending(id) > 0:
			Run.toast(tr("{name} mastery {n}. Choose an upgrade in the spellbook (T).").format({"name": nm, "n": after}), c)
	var il := insight_level()
	if il > insight_before: Run.toast(tr("Arcane insight {n}: {label}.").format({"n": il, "label": tr(insight_reward(il).label)}), Color("#ffd76a"))
	for l in LANDMARKS:
		if not _earned.has(l.id) and l.test.call():
			_earned[l.id] = true
			Run.toast(tr("Landmark reached: {name}. {desc}").format({"name": tr(l.name), "desc": tr(l.desc)}), Color("#ffd76a"))
	for other in Magic.ALL_IDS:
		if Magic.def(other).kind != "derived" or _opened.has(other) or not unlocked(other): continue
		_opened[other] = true
		Run.toast(tr("{name} opened up: you understand both of its parents.").format({"name": tr(Magic.def(other).name)}), Magic.color(other))

# ---------- infusion ----------
## A spell can be infused once its own element reaches this mastery.
const INFUSE_AT := 10

## Strength tier of an infusion, from the infused element's mastery: 0 none, 1 a chance, 2 always, 3 full strength.
func inf_tier(inf: String) -> int:
	var L := level_of(inf) if unlocked(inf) else 0
	return 3 if L >= 15 else (2 if L >= 5 else (1 if L >= 1 else 0))


## How many of the infused element's milestones a spell can carry: one per 10 levels.
func carry_max(inf: String) -> int: return level_of(inf) / 10
## An infused spell sets off its own combo only when both elements are at mastery 20.
func self_combo(el: String, inf: String) -> bool: return level_of(el) >= 20 and level_of(inf) >= 20


## The infusion of slot i, if it is valid right now: {inf, carry}, or null.
func slot_infusion(i: int) -> Variant:
	var s: Dictionary = Save.d.slots[i]
	var el = s.get("el")
	var inf = s.get("inf")
	if el == null or inf == null or inf == el or level_of(el) < INFUSE_AT or inf_tier(inf) == 0: return null
	var carry := []
	for n in s.get("carry", []):
		if mile(inf, n) and carry.size() < carry_max(inf): carry.append(n)
	return {"inf": inf, "carry": carry}


## Every number that modifies a spell of this element and form.
func mods_for(el: String, form: String) -> Dictionary:
	var mk := "f:" + el + form
	var v = _memo.get(mk)
	if v == null:
		v = _raw_mods_for(el, form)
		_memo[mk] = v
	var m: Dictionary = v.duplicate()
	# blessings from absorbing an element in a trouble, while they last (not memoised: they run out)
	for b in Save.d.get("blessings", []):
		if b.el == el and b.until > Save.d.played: m[b.stat] += b.v
	return m


func _raw_mods_for(el: String, form: String) -> Dictionary:
	var m := {"dmg": char_stat("dmg") + .03 * (Save.d.lvl - 1) + insight_bonus("dmg"), "area": 0.0,
		"cdr": insight_bonus("cdr") + (.1 if landmark("shape") else 0.0), "range": 0.0, "speed": 0.0, "crit": .05, "mana": 0.0,
		"statusDur": .25 if landmark("sense") else 0.0, "statusStr": 0.0, "vsStatus": 0.0, "combo": .3 if landmark("harmony") else 0.0}
	m.mana -= char_stat("manaCost")
	m.cdr += char_stat("cdr")
	# Wind's own payoff: fast and sharp. Wind spells recover and fly 15% faster and crit 15% more often.
	m.speed += MagicData.EL_SPEED[el]
	if el == "wind":
		m.cdr += .15
		m.crit += .15
	for id in [el, form]:
		for L in Magic.choice_levels(id):
			var opts := Magic.options(id, L)
			for i in opts.size():
				if opt_on(id, L, i): m[opts[i].stat] += opts[i].v
	return m

# ---------- the world level ----------
## Every seal (a dungeon conquered) raises the creatures of every area and dungeon by WORLD_STEP levels.
const WORLD_STEP := 3

func zone_levels(id: String) -> Array:
	var z: Dictionary = WorldData.ZONES[id]
	var b: int = 0 if z.get("safe", false) else WORLD_STEP * Save.d.seals.size()
	return [int(z.lvl[0]) + b, int(z.lvl[1]) + b]

## Robe colours you can choose for your mage (each has its own sprite: assets/people/mage-<name>.png).
const ROBES := {"purple": "#7d5cc0", "blue": "#4f80c4", "red": "#c04a4a", "green": "#4f9160", "teal": "#3aa0a0", "black": "#3d3548", "white": "#e6e0d2", "gold": "#c99c4a"}

class_name Combat
## Damage, statuses, combos, control and deaths: the browser's combat.ts, line by line, with the same names in
## snake_case. Every function takes Bodies (you or creatures) and works on Run's lists.

const BASE_STATUS := {"fire": 3.0, "earth": 1.5, "wind": 3.0, "water": 4.0, "frost": 3.0, "lightning": 3.0, "steel": 4.0, "plant": 1.5, "steam": 3.0, "sand": 3.0}
## Forms held down: they hit many times a second, so per-hit bonuses such as Eroded are rationed for them.
const HELD := ["channel", "beam", "orbit", "aura"]
const COMBO_POWER := {"steam": 1.6, "forge": 1.3, "overload": 1.8, "entangle": .8, "freeze": 1.2, "sandstorm": .7}

static var _dash_dodge_at := -1.0
static var _lava_warn_at := -99.0
static var _wild_t := 0.0
static var _storm_t := 0.0


## Timers and counters back to their start (tests; the browser kept them per page).
static func reset_module() -> void:
	_dash_dodge_at = -1.0
	_lava_warn_at = -99.0
	_wild_t = 0.0
	_storm_t = 0.0


static func M(id: String, n: String) -> bool: return Rules.mile(id, n)


## A spell's chance to crit with this form (its coefficient applied), for the book and for the roll.
static func crit_chance(mods: Dictionary, form) -> float:
	return maxf(0.0, mods.crit) * float(MagicData.CRIT_COEF.get(form, 1.0))


## Roll a critical tier from a chance: 0 none, 1 critical, 2 overcrit, 3 double overcrit...
## Tests and the review sheets can fix the tier (-1: roll as usual).
static var force_tier := -1


static func crit_tier(chance: float) -> int:
	if force_tier >= 0: return force_tier
	var n := floori(maxf(0.0, chance))
	return n + (1 if Run.rand() < chance - n else 0)


## The chance as the book says it: "35%", "107% · overcrit 7%", "215% · double overcrit 15%".
static func crit_label(chance: float) -> String:
	var p := roundi(chance * 100)
	if chance < 1.0: return "%d%%" % p
	var rest := roundi((chance - floorf(chance)) * 100)
	var name := "overcrit {n}%" if chance < 2.0 else "double overcrit {n}%"
	return "%d%% · %s" % [p, TranslationServer.translate(name).format({"n": rest})]
static func C(el: String) -> Color: return Color(MagicData.ELEMENTS[el].c) if el != "" else PLAIN
## Blows and arrows (el ""): no element, nothing to learn from them.
const PLAIN := Color("#d8cfc0")
static func _seal(id: String) -> bool: return Save.d.seals.has(id)
static func _is_trouble(t: Body) -> bool: return t is Enemy and t.trouble != ""


# ---------- damage ----------
static func taken_mult(t: Body, by_player: bool) -> float:
	var m := 1.0
	# the Forgemother's armour, by how hot she is (v0.79)
	if Forge.is_mother(t): m *= ForgeData.TAKES[Forge.temper()]
	if DeepHeart.is_it(t) and DeepHeart.w.wide > 0: m *= HeartData.WIDE
	if ArchiveMaster.is_it(t): m *= ArchiveMaster.takes()
	if t is Enemy: m *= Nest.takes(t) * Hunts.takes(t)
	if t.has_meta("cracked"): m *= 1 + Channels.cracked(t)      # (by the drill)
	if Lamps.is_sip(t): m *= Lamps.takes(t)
	# Status strength (t.mag) scales each status's main number.
	if t.st.lightning > 0: m *= 1 + (.5 if by_player and M("lightning", "Conduit") else .25) * t.mag.lightning
	if t.st.steel > 0: m *= 1 + (.3 if by_player and M("steel", "Sunder") else .1) * t.mag.steel
	if by_player and t.st.water > 0 and M("water", "Conductive"): m *= 1.15
	if by_player and t.st.earth > 0 and M("earth", "Mountain"): m *= 1.25
	if by_player and t.st.earth > 0 and _seal("stone"): m *= 1.15
	# Mired enemies only slow down; the Erosion milestone adds damage taken on top.
	if t.st.sand > 0 and by_player: m *= 1 + t.erode
	if by_player and t.st.water > 0 and _seal("tides"): m *= 1.1
	if by_player and t.st.plant > 0 and M("plant", "Bramble"): m *= 1.2
	if by_player and t.st.frost > 0 and M("frost", "Shiver"): m *= 1.15
	if by_player and t.st.wind > 0 and _seal("gales"): m *= 1.15
	return m


## Deal damage to any body after its vulnerabilities. Returns the damage done.
## A critical hit's number: white, an overcrit gold, a double overcrit rose; each a size bigger.
const TIER_INK := [Color.WHITE, Color.WHITE, Color("#ffd76a"), Color("#ffb3e6")]


static func deal(t: Body, amount: float, c: Color, by_player: bool, share_web := true, tier := 0) -> float:
	if t.hp <= 0 or _is_trouble(t): return 0.0
	if t is Enemy and Colossus.is_it(t) and Colossus.together(): return 0.0      # (that one is broken, not worn down)
	if t is Enemy and WaterFoes.shut(t): return 0.0      # (inside its inkwell)
	if t is Enemy:
		# someone who yields is not touched by your magic; striking an outlaw makes the camp fight you
		if t.yielded != "": return 0.0
		if by_player and t.camp != "" and not t.provoked:
			for o in Run.E:
				if o.camp == t.camp: o.provoked = true
			t.aggro = true
	var v := Cage.cap(t, amount * taken_mult(t, by_player))
	if t.team == "player":
		var P: Player = t
		if P.iframes > 0: return 0.0
		if Run.rand() < Rules.char_stat("dodge"):
			Run.txt(P.x, P.y - 18, "Evaded", "#cfe")
			return 0.0
		v *= 1 - Rules.char_stat("armor") - (.1 if _seal("stone") else 0.0) - (.15 if Auras.on() and M("aura", "Ward") else 0.0) - (.3 if Run.sanct > 0 else 0.0) - (HearthData.SETTLED if Hearth.gift("earth") else 0.0)
		var ms := Rules.char_stat("manaShield") if Armours.yours().is_empty() else 0.0
		if ms > 0:
			var from_mana := minf(P.mana, v * ms)
			P.mana -= from_mana
			v -= from_mana
		if not Run.ARMS.is_empty():
			v = Armours.pays(v)
			if v <= 0: return 0.0
	t.hp -= v
	if by_player and not Run.ARMS.is_empty(): Armours.drinks(v)
	# a chief the Order wants alive (contract c_rope) is beaten, not killed: it yields instead (v0.66.1)
	if t.hp <= 0 and t is Enemy and Guild.spare_chief(t): t.hp = 1.0
	if t is Enemy:
		WaterFoes.stung(t)
		Witch.spared(t)
		Deaf.spared(t)
		Porter.spared(t)
	Run.txt(t.x + Run.rand() * 14 - 7, t.y - t.r - 4, str(roundi(v)), Color("#ff8080") if t.team == "player" else c, false, 0.0, tier)
	if t.team == "player": Run.shake = maxf(Run.shake, minf(.35, .08 + v / t.max))
	if share_web and by_player and t.web > 0:
		for o in Run.E:
			if o != t and o.web > 0 and o.web_id == t.web_id: deal(o, v * .2, Color("#b9a8ff"), true, false)
	return v


static func speed_factor(e: Body, by_player_milestones: bool) -> float:
	if e.stun > 0 or e.frozen > 0 or e.st.plant > 0 or Lances.buried(e) or e == Run.P and RimeFoes.caught(): return 0.0
	# (wading a ford or a flood, or carried by a wind you conjured)
	var f := Crossing.pace(e.position) * Sinking.pace(e.position) * Pulse.pace(e.position) * Artifacts.winds(e)
	if e.held > 0: f *= .25
	if e == Run.P: f *= Traps.yours.get("pace", 1.0)
	if e.has_meta("paced"): f *= Channels.pace(e)
	if not Run.WAVES.is_empty(): f *= Waves.pace(e)
	if e.st.frost > 0: f *= 1 - minf(.8, (.4 if by_player_milestones and M("frost", "Chill") else .25) * e.mag.frost)
	if e.st.water > 0 and by_player_milestones and M("water", "Waterlogged"): f *= .75
	if e.st.earth > 0 and by_player_milestones and M("earth", "Anchor"): f *= .6
	# Sand holds: 40% slower (60% with Quicksand), but only 20% on you, like other statuses that hit you softer.
	if e.st.sand > 0: f *= 1 - minf(.8, (.2 if e.team == "player" else .6 if by_player_milestones and M("sand", "Quicksand") else .4) * e.mag.sand)
	if e.st.steam > 0 and by_player_milestones and M("steam", "Choke"): f *= .75
	return f


static func push(e: Body, fx: float, fy: float, force: float) -> void:
	var dx := e.x - fx
	var dy := e.y - fy
	var d := Vector2(dx, dy).length()
	if d == 0: d = 1
	var k := control(e, "move")
	e.kx += dx / d * force * k
	e.ky += dy / d * force * k


# ---------- control on strong creatures (CONTROL in data/magic) ----------
## How much of a control effect lands on t: all of it on you and on normal creatures; less on elites and bosses,
## and less each time that kind lands, until it fades. weight: how much this one counts toward the resistance
## (1 for a stun or a shove; per-frame pulls pass their dt).
static func control(t: Body, kind: String, weight := 1.0) -> float:
	if t.team != "enemy": return 1.0
	var e: Enemy = t
	if e.tier == "normal" or e.trouble != "": return 1.0
	var c: Dictionary = MagicData.CONTROL[e.tier]
	if e.cc_res.is_empty(): e.cc_res = {"stun": 0.0, "freeze": 0.0, "root": 0.0, "move": 0.0}
	var res: Dictionary = e.cc_res
	var k: float = (c.moveTake if kind == "move" else c.take) * (1 - res[kind])
	res[kind] = minf(c.cap, res[kind] + c.step * weight * (.5 if kind == "move" else 1.0))
	if kind != "move" and weight >= 1 and k < .2 and Run.time - e.resist_txt > 1.5:
		e.resist_txt = Run.time
		Run.txt(e.x, e.y - e.r - 20, "Resists", "#cfc9ef")
	return k


## Stun, freeze or root a body for s seconds, after its resistance.
static func stun_e(t: Body, s: float) -> void: if t != Run.P or not Armours.firm(): t.stun = maxf(t.stun, s * control(t, "stun"))
## (The warm stone: a creature's cold doesn't get into you.)
static func warm(t: Body) -> bool: return t == Run.P and Artifacts.worn("warmstone")
static func freeze_e(t: Body, s: float) -> void:
	if warm(t): return Artifacts.breathes()
	t.frozen = maxf(t.frozen, s * control(t, "freeze"))
static func root_e(t: Body, s: float) -> void: t.st.plant = maxf(t.st.plant, s * control(t, "root"))
## Shove t by (fx, fy), after its resistance.
static func shove(t: Body, fx: float, fy: float, weight := 1.0) -> void:
	var k := control(t, "move", weight)
	t.kx += fx * k
	t.ky += fy * k


# ---------- statuses ----------
## How many stacks of burning you can keep on an enemy: 3 to start, +1 at fire mastery 10, 20 and 30, +3 with Stoke.
static func burn_max() -> int:
	var n := 3
	for L in [10, 20, 30]:
		if Rules.level_of("fire") >= L: n += 1
	return n + (3 if M("fire", "Stoke") else 0)


static func apply_status(t: Body, el: String, hit_dmg: float, mods, by_player: bool, from_x: float, from_y: float, infused := false) -> void:
	if el == "frost" and warm(t): return Artifacts.breathes(Vector2(from_x, from_y))
	if not BASE_STATUS.has(el): return      # (light and darkness leave none: Flames, Umbra)
	# A status applied through an infusion only gets the milestones the spell carries.
	var pm := func(id: String, n: String) -> bool:
		return by_player and M(id, n) and (not infused or (mods != null and mods.get("carry", []).has(n)))
	var dur: float = BASE_STATUS[el] * (1 + (mods.statusDur if mods else 0.0))
	var strn: float = 1 + (mods.statusStr if mods else 0.0)
	t.mag[el] = maxf(t.mag[el], strn) if t.st[el] > 0 else strn
	match el:
		"fire":
			# Burning does not depend on how hard the hit was: each fire hit adds stacks, and each stack burns for a set
			# amount that grows with your fire mastery and damage bonuses.
			if pm.call("fire", "Kindling"): dur *= 1.5
			var max_stacks := burn_max() if by_player else 3
			var per_stack: float
			if by_player:
				per_stack = 3 * (1 + (mods.dmg if mods else 0.0)) * (1 + .03 * Rules.level_of("fire")) * (1.6 if pm.call("fire", "Inferno") else 1.0) * (1.2 if _seal("embers") else 1.0)
			else: per_stack = maxf(.5, t.max * .006)
			t.burn_dps = maxf(t.burn_dps if t.st.fire > 0 else 0.0, per_stack * strn)
			t.burn_stacks = mini(max_stacks, (t.burn_stacks if t.st.fire > 0 else 0) + (2 if pm.call("fire", "Flashpoint") else 1))
		"earth":
			# Earth staggers instead of pushing: a short stun, then a fixed 1.5 seconds before earth can stun again.
			if t.stun_cd <= 0:
				t.stun_cd = 1.5
				var s: float = (.2 if t.team == "player" else .4) * strn * (1.5 if pm.call("earth", "Heavy") else 1.0) * (1 + (mods.statusDur if mods else 0.0))
				stun_e(t, s)
				if pm.call("earth", "Tremor"):
					for o in Run.enemies_near(t.x, t.y, 70):
						if o != t: stun_e(o, s * .6)
			if pm.call("earth", "Petrify"):
				t.stag_hits = t.stag_hits.filter(func(h): return Run.time - h < 5)
				t.stag_hits.append(Run.time)
				if t.stag_hits.size() >= 3:
					stun_e(t, 2)
					t.stag_hits = []
					Run.txt(t.x, t.y - 30, "Petrified", C("earth"), true)
		"wind":
			push(t, from_x, from_y, 50 * strn * (1.6 if pm.call("wind", "Gust") else 1.0))
			# Eroded: +3 damage to every hit, growing like a burning stack (damage bonuses and wind mastery);
			# when a creature erodes you, half as much, growing with your health.
			var wd: float = 3 * (1 + (mods.dmg if mods else 0.0)) * (1 + .03 * Rules.level_of("wind")) if by_player else maxf(.75, t.max * .015)
			t.wind_dmg = maxf(t.wind_dmg if t.st.wind > 0 else 0.0, wd * strn)
			if pm.call("wind", "Updraft"): stun_e(t, .4)
		"water":
			# Each soak on an already soaked target adds a layer, up to 3.
			t.soak = mini(3, t.soak + 1) if t.st.water > 0 else 1
			if pm.call("water", "Drench"): dur *= 2
			if by_player and _seal("tides"): dur *= 1.5
		"frost":
			if pm.call("frost", "Deep freeze") and not Channels.breathing:
				t.chill_n += Waves.chills(t)
				if t.chill_n >= 3:
					t.chill_n = 0
					freeze_e(t, 1.5 * (1.5 if pm.call("frost", "Permafrost") else 1.0))
					Run.txt(t.x, t.y - 30, "Frozen", C("frost"), true)
		"lightning":
			if pm.call("lightning", "Charged"): dur *= 1.5
			if pm.call("lightning", "Jolt") and t.st.lightning > 0: stun_e(t, .2)
		"steam":
			if pm.call("steam", "Haze"): dur *= 1.5
			if pm.call("steam", "Humid"): t.st.water = maxf(t.st.water, 3)
			t.steam_dps = maxf(t.steam_dps if t.st.steam > 0 else 0.0, hit_dmg * .25 * strn * (1.4 if pm.call("steam", "Blister") else 1.0))
		"sand":
			if pm.call("sand", "Grit"): dur *= 1.5
			if pm.call("sand", "Bury") and t.st.sand > 0: stun_e(t, .3)
			t.sand_dps = maxf(t.sand_dps if t.st.sand > 0 else 0.0, hit_dmg * .2 * strn) if pm.call("sand", "Abrasion") else 0.0
		"steel":
			if pm.call("steel", "Rend"): t.bleed_dps = maxf(t.bleed_dps if t.st.steel > 0 else 0.0, hit_dmg * .25 * strn)
		"plant":
			if pm.call("plant", "Overgrowth"): dur *= 1.5
			# Roots have no number to scale, so status strength makes them hurt: 1 damage per second per 10% strength.
			t.root_dps = (hit_dmg * .3 * strn if pm.call("plant", "Thorns") else 0.0) + 10 * (strn - 1)
			# plant's status is a root: strong creatures resist it like any other control
			dur *= control(t, "root")
	t.st[el] = maxf(t.st[el], dur)


# ---------- combos ----------
static func react(cb: Dictionary, e: Enemy, hit_dmg: float, mods: Dictionary) -> void:
	if not Save.d.found.get(cb.id, false):
		Save.d.found[cb.id] = true
		Run.toast(TranslationServer.translate("Combo discovered: {name}. {desc}").format({"name": TranslationServer.translate(cb.name), "desc": TranslationServer.translate(cb.desc)}), Color(cb.c))
		if MagicData.COMBO_REVEALS.has(cb.id): Rules.reveal(MagicData.COMBO_REVEALS[cb.id])
		Save.save()
	Rules.gain(cb.a, 1.5)
	Rules.gain(cb.b, 1.5)
	if Rules.landmark("harmony"): Run.P.mana = minf(Run.P.max_mana, Run.P.mana + 5)
	var d: float = hit_dmg * COMBO_POWER[cb.id] * (1 + mods.combo)
	var c := Color(cb.c)
	Run.txt(e.x, e.y - 34, TranslationServer.translate(cb.name) + "!", c, true)
	match cb.id:
		"steam":
			Run.ring(e.x, e.y, 80, c, .45)
			for o in Run.enemies_near(e.x, e.y, 80): deal(o, d, c, true)
		"forge":
			Run.ring(e.x, e.y, 80, c, .45)
			for o in Run.enemies_near(e.x, e.y, 80):
				deal(o, d, c, true)
				o.st.steel = maxf(o.st.steel, 4)
		"overload":
			Run.ring(e.x, e.y, 85, c, .45)
			for o in Run.enemies_near(e.x, e.y, 85):
				deal(o, d, c, true)
				push(o, e.x, e.y, 320)
		"entangle":
			Run.ring(e.x, e.y, 80, c, .45)
			for o in Run.enemies_near(e.x, e.y, 80):
				deal(o, d, c, true)
				root_e(o, 2)
		"freeze":
			Run.ring(e.x, e.y, 36, c, .45)
			deal(e, d, c, true)
			freeze_e(e, 2)
		"sandstorm":
			Run.ring(e.x, e.y, 110, c, .5)
			for o in Run.enemies_near(e.x, e.y, 110):
				deal(o, d, c, true)
				o.cd = maxf(o.cd, 2.5)
				stun_e(o, .4)


# ---------- your spells hitting creatures ----------
## An armoured boss is open while staggered, stunned or frozen, and for 3 seconds out of every 12 by itself.
static func armour_open(e: Enemy) -> bool:
	# (the Stoneheart, in its own hall, never opens by itself, v0.90)
	if DeepHeart.is_it(e): return DeepHeart.open(e)
	return e.st.earth > 0 or e.stun > 0 or e.frozen > 0 or fmod(Run.time, 12) < 3


## One of your spells, of element el, hitting creature e for base damage before modifiers.
## opts: no_proc (skip on-hit milestones, so procs don't chain), form, no_status.
static func hit_enemy(e: Enemy, base: float, el: String, mods: Dictionary, opts := {}) -> void:
	if e.hp <= 0 or not Storeys.reaches(Storeys.yours_now(), e): return
	if WaterFoes.shut(e): return WaterFoes.knock(e)
	if e.trouble != "": MagicMarks.trouble(e, el, opts)
	if e.trouble != "" and el in MagicData.LATE: return      # (what light and darkness do to things is not decided yet)
	# not a creature: a trouble in the world, which reacts to the element instead
	if e.trouble.begins_with("seal"):
		RuneTrial.hit(e)
		return
	if Forge.is_stand_in(e):
		Forge.hit(e, el, String(opts.get("form", "")))
		return
	if Deep.is_stand_in(e):
		Deep.hit(e, el, String(opts.get("form", "")))
		return
	if DeepHeart.is_stand_in(e):
		DeepHeart.hit(e, el, String(opts.get("form", "")))
		return
	if Archive.is_stand_in(e):
		Archive.hit(e, el, String(opts.get("form", "")))
		return
	if Glassworks.is_stand_in(e):
		Glassworks.hit(e, el, String(opts.get("form", "")), opts.get("way", Vector2.ZERO))
		return
	if Foundry.is_stand_in(e):
		Foundry.hit(e, el, String(opts.get("form", "")), opts.get("at", e.position))
		return
	if Cellar.is_stand_in(e):
		Cellar.hit(e, el)
		return
	if Surge.is_stand_in(e):
		Surge.hit(e, el, String(opts.get("form", "")))
		return
	if AshSecrets.is_stand_in(e):
		AshSecrets.hit(e, el, str(opts.get("form", "")))
		return
	if Porter.is_stand_in(e):
		Porter.hit(e, el, str(opts.get("form", "")))
		return
	if Spill.is_stand_in(e):
		Spill.hit(e, el, str(opts.get("form", "")))
		return
	if Favour.is_stand_in(e):
		Favour.hit(e, el, str(opts.get("form", "")))
		return
	if Drop.is_stand_in(e):
		Drop.hit(e, el, str(opts.get("form", "")))
		return
	if Smoke.is_stand_in(e):
		Smoke.hit(e, el, str(opts.get("form", "")))
		return
	if Prep.is_stand_in(e):
		Prep.hit(e, el, str(opts.get("form", "")))
		return
	if Missing.is_stand_in(e):
		Missing.hit(e, el, str(opts.get("form", "")))
		return
	if Escort.is_stand_in(e):
		Escort.hit(e, el, str(opts.get("form", "")))
		return
	if RimeFoes.is_stand_in(e):
		RimeFoes.hit(e, el)
		return
	if Cage.is_stand_in(e):
		Cage.hit(e, el)
		return
	if Props.is_stand_in(e):
		Props.hit(e, el, str(opts.get("form", "")))
		return
	if RimeSecrets.is_stand_in(e):
		RimeSecrets.hit(e, el, str(opts.get("form", "")))
		return
	if Pulse.is_stand_in(e):
		Pulse.hit(e, el, str(opts.get("form", "")))
		return
	if Basins.is_stand_in(e):
		Basins.hit(e, el, str(opts.get("form", "")))
		return
	if Nest.is_stand_in(e):
		Nest.hit(e, el, str(opts.get("form", "")))
		return
	Nest.struck(e)
	Escort.struck(e)
	if GaleSecrets.is_stand_in(e):
		GaleSecrets.hit(e, el, str(opts.get("form", "")))
		return
	if Kite.is_stand_in(e):
		Kite.hit(e, el, str(opts.get("form", "")))
		return
	if Chick.is_stand_in(e):
		Chick.hit(e, el, str(opts.get("form", "")))
		return
	if Spout.is_stand_in(e):
		Spout.hit(e, el, str(opts.get("form", "")))
		return
	if Flow.is_stand_in(e):
		Flow.hit(e, el, str(opts.get("form", "")))
		return
	if Witch.is_stand_in(e):
		Witch.hit(e, el, String(opts.get("form", "")))
		return
	Witch.struck(e, String(opts.get("form", "")))
	if Hermit.struck(e, Run.P.position): return
	if Colossus.shrugs(e, el, String(opts.get("form", ""))): return
	if OpenDoor.is_stand_in(e):
		OpenDoor.hit(e, el, String(opts.get("form", "")))
		return
	if Quarry.is_stand_in(e):
		Quarry.hit(e, el, String(opts.get("form", "")), opts.get("at", e.position))
		return
	if QuarrySecrets.is_stand_in(e):
		QuarrySecrets.hit(e, el, String(opts.get("form", "")))
		return
	if Sinking.is_stand_in(e):
		Sinking.hit(e, el, String(opts.get("form", "")))
		return
	if Sill.is_stand_in(e):
		Sill.hit(e, el, String(opts.get("form", "")), opts.get("at", e.position))
		return
	if Burrow.is_stand_in(e):
		Burrow.hit(e, el, String(opts.get("form", "")))
		return
	if Hush.is_stand_in(e):
		Hush.hit(e, el)
		return
	if Lamps.is_stand_in(e):
		Lamps.hit(e, el)
		return
	if Spire.is_stand_in(e):
		Spire.hit(e, el, String(opts.get("form", "")))
		return
	if e.trouble != "":
		Troubles.hit(e, base * (1 + mods.dmg), el, opts.get("form"))
		return
	Bestiary.struck(e, el)
	Artifacts.struck(e, el)
	Hunts.struck(e, el, String(opts.get("form", "")))
	Cage.struck(e, el)
	if not Run.NOVAS.is_empty(): Novas.struck(e, opts)
	if e.has_meta("upheld"): OrbWays.struck(e, opts)
	if e.has_meta("boil"): Chains.struck(e)
	if not Beams.on.is_empty(): base = Beams.plucked(e, base, el, opts)
	e.angry = Run.time      # (who fights beside you is safe from it for a while)
	# (the Archivist, under the water, v0.94)
	if ArchiveMaster.shrugs(e, el): return
	# your magic from higher ground hits harder (v0.68)
	var dune := Waves.up(Run.P) - Waves.up(e)      # (up on your own dune)
	if Heights.has(Run.zone) or dune > 0: base *= Heights.adv(Storeys.height(Run.P) + maxf(0, dune), Storeys.height(e))
	if Forge.is_mother(e): Forge.strike_mother(e, el, opts.get("form"))
	var no_proc: bool = opts.get("no_proc", false)
	var no_status: bool = opts.get("no_status", false)
	var form = opts.get("form")
	# The infusion this hit carries: its element, and which of that element's milestones also run on this spell.
	var inf = mods.get("inf") if mods.get("inf") != null and mods.get("inf") != el else null
	var carry: Array = mods.get("carry", [])
	var hm := func(x: String, n: String) -> bool: return (el == x and M(x, n)) or (inf == x and carry.has(n) and M(x, n))
	# Hitting one creature alerts its whole pack.
	if not e.aggro:
		for o in Run.enemies_near(e.x, e.y, 260): if o.wits.is_empty(): o.aggro = true
	if e.yielded == "": e.aggro = true
	Sight.noise(e.position, el)
	if el != "": Sound.play("hit_" + el, e.position)
	var d: float = base * (1 + mods.dmg) * Traps.yours.get("weak", 1.0)
	if el == "earth": d *= 1.3
	# "+X% damage to Burning enemies": only the status of this spell's own element
	if e.st[el] > 0: d *= 1 + mods.vsStatus
	if e.st.fire > 0 and hm.call("fire", "Searing"): d *= 1.2
	if e.hp >= e.max and hm.call("steel", "Honed"): d *= 1.2
	if el == "earth" and e.st.frost > 0 and M("frost", "Brittle"): d *= 1.25
	if (e.stun > 0 or e.frozen > 0) and hm.call("earth", "Crush"): d *= 1.4
	if hm.call("earth", "Boulder") and not no_proc:
		Run.counters.earthHits += 1
		if Run.counters.earthHits % 4 == 0:
			d *= 3
			Run.txt(e.x, e.y - 30, "Boulder", C("earth"), true)
	# Water's own payoff: a water hit on an enemy soaked 3 layers deep (2 with Pressure) crashes for 60% more and splashes.
	var crash: bool = el == "water" and e.st.water > 0 and e.soak >= (2 if M("water", "Pressure") else 3)
	if crash:
		d *= 1 + .6 * (1 + mods.statusStr)
		e.soak = 0
	if e.st.plant > 0 and hm.call("plant", "Strangle"): d *= 1.4
	if (el == "fire" or el == "water") and e.st.steam > 0 and M("steam", "Searing mist"): d *= 1.15
	if e.st.steam > 0 and hm.call("steam", "Superheated"): d *= 1.3
	# The critical tier: rolled when the spell was cast (the whole cast shares it), or here for held pulses and hits
	# that come from no cast. Chances that depend on this enemy roll here and can raise it one tier.
	var coef: float = MagicData.CRIT_COEF.get(form, 1.0)
	var ct: int = mods.tier if mods.has("tier") else crit_tier(crit_chance(mods, form))
	var bonus := 0.0
	if e.st.fire > 0 and hm.call("fire", "Cauterize"): bonus += .25
	if hm.call("wind", "Shear"): bonus += .2
	if hm.call("steel", "Keen edge") or hm.call("lightning", "Static") or hm.call("sand", "Sandblast"): bonus += .15
	if bonus > 0 and Run.rand() < bonus * coef: ct += 1
	var crit := ct > 0
	# Eroded: every hit takes a flat amount more, from any element; held forms add it at most twice a second per enemy.
	if e.st.wind > 0 and e.wind_dmg > 0:
		var rationed: bool = form in HELD or opts.has("again")
		if not rationed or Run.time - e.wind_t >= .5:
			d += e.wind_dmg
			if rationed: e.wind_t = Run.time
	if e.def.get("armored", false) and not armour_open(e):
		d *= .25
		if Run.rand() < .15: Run.txt(e.x, e.y - e.r - 18, HeartData.SHUT if DeepHeart.is_it(e) else "Armoured: stagger it", "#c99a66")
	if crit: d *= pow(MagicData.CRIT_MULT, ct)
	var was_staggered: bool = e.st.earth > 0
	var was_burning: bool = e.st.fire > 0
	var done := deal(e, d, TIER_INK[mini(ct, TIER_INK.size() - 1)] if crit else C(el), true, true, ct)
	if not Run.LINKS.is_empty(): Chains.felt(e, done)
	if crash:
		Run.txt(e.x, e.y - 30, "Crash", C("water"), true)
		Run.ring(e.x, e.y, 64, C("water"), .4)
		for o in Run.enemies_near(e.x, e.y, 64):
			if o != e:
				deal(o, done * .4, C("water"), true)
				o.st.water = maxf(o.st.water, BASE_STATUS.water)
				o.soak = maxi(o.soak, 1)
	if el == "light": Flames.hit(e, base, mods, opts)
	elif el == "dark": Umbra.hit(e, base, mods, opts)
	if not opts.has("again"):      # (a trap's second strike on the same one teaches nothing new)
		Rules.gain(el, .25)
		if form: Rules.gain(form, .25)

	# Convergence: this spell also carries a random other base element.
	if Run.converge > 0 and not no_proc and MagicData.BASE_ELS.has(el):
		var others := MagicData.BASE_ELS.filter(func(b): return b != el)
		var extra: String = others[int(Run.rand() * others.size()) % others.size()]
		e.st[extra] = maxf(e.st[extra], .1)
	# what it is made of (a hit that leaves no status only finds the cracks of another)
	Natures.found_crack(e)
	if no_status: Natures.cut(e, el)
	else: Natures.react(e, el, done, mods)
	# Combo: two base elements' statuses meeting on one enemy. A hit that leaves no status (an orb's splash, a cone)
	# sets none off.
	var reacted := false
	if MagicData.BASE_ELS.has(el) and not no_status:
		for other in MagicData.BASE_ELS:
			if other == el or e.st[other] <= 0: continue
			if other == inf and not Rules.self_combo(el, inf): continue
			var cb = Magic.combo_for(el, other)
			if cb == null: continue
			e.st[other] = 0.0
			if other == "water": e.soak = 0
			react(cb, e, done, mods)
			reacted = true
			break
	if not reacted and not no_status: apply_status(e, el, done, mods, true, Run.P.x, Run.P.y)
	if inf != null and e.hp > 0:
		# The infused element leaves its status: a chance at tier 1, always at tier 2, at full strength at tier 3.
		var tier := Rules.inf_tier(inf)
		if tier >= 2 or Run.rand() < .3:
			Natures.react(e, inf, done * .5, mods)
			apply_status(e, inf, done * (1.0 if tier >= 3 else .5), mods, true, Run.P.x, Run.P.y, true)
	if no_proc: return

	# Milestones that trigger on hit.
	if was_staggered and hm.call("earth", "Quake"):
		Run.ring(e.x, e.y, 70, C("earth"), .3)
		for o in Run.enemies_near(e.x, e.y, 70):
			if o != e: deal(o, done * .3, C("earth"), true)
	if was_burning and hm.call("fire", "Backdraft"):
		Run.counters.backdraft += 1
		if Run.counters.backdraft % 5 == 0: explode(e)
	if hm.call("water", "Splash"):
		for o in Run.enemies_near(e.x, e.y, 60):
			if o != e: o.st.water = maxf(o.st.water, 3)
	if hm.call("water", "Current"):
		var v := Vector2(Run.P.x - e.x, Run.P.y - e.y)
		var dd := v.length() if v.length() > 0 else 1.0
		shove(e, v.x / dd * 180, v.y / dd * 180)
	if hm.call("water", "Upwelling"):
		Run.counters.upwelling += 1
		if Run.counters.upwelling % 7 == 0:
			Run.ring(e.x, e.y, 40, C("water"), .4)
			Run.line(e.x, e.y + 20, e.x, e.y - 60, C("water"), 10, .35)
			deal(e, base * 1.5 * (1 + mods.dmg), C("water"), true)
	if was_staggered and hm.call("earth", "Aftershock"):
		Run.after(.5, func():
			if is_instance_valid(e) and e.hp > 0:
				Run.ring(e.x, e.y, 26, C("earth"))
				deal(e, done * .4, C("earth"), true))
	if hm.call("steel", "Shrapnel"):
		var o := Run.nearest_enemy(e.x, e.y, 90, [e])
		if o:
			Run.line(e.x, e.y, o.x, o.y, C("steel"), 2)
			hit_enemy(o, base * .3, "steel", mods, {"no_proc": true})
	if hm.call("lightning", "Spark"):
		var o := Run.nearest_enemy(e.x, e.y, 100, [e])
		if o:
			Run.line(e.x, e.y, o.x, o.y, C("lightning"), 2)
			hit_enemy(o, base * .3, "lightning", mods, {"no_proc": true})
	if hm.call("lightning", "Thunderclap"):
		Run.counters.lightningHits += 1
		if Run.counters.lightningHits % 5 == 0:
			Run.line(e.x, e.y - 260, e.x, e.y, C("lightning"), 5, .3)
			Run.ring(e.x, e.y, 50, C("lightning"))
			for o in Run.enemies_near(e.x, e.y, 50): hit_enemy(o, base * .8, "lightning", mods, {"no_proc": true})
	if hm.call("water", "Tidal"):
		Run.counters.waterHits += 1
		if Run.counters.waterHits % 5 == 0:
			Run.ring(e.x, e.y, 85, C("water"), .45)
			for o in Run.enemies_near(e.x, e.y, 85): hit_enemy(o, base * .5, "water", mods, {"no_proc": true})
	if hm.call("wind", "Vortex"):
		for o in Run.enemies_near(e.x, e.y, 100):
			if o != e: shove(o, (e.x - o.x) * 4, (e.y - o.y) * 4)
	if crit and hm.call("frost", "Flash freeze"): freeze_e(e, 1.5 if M("frost", "Permafrost") else 1.0)
	if hm.call("frost", "Absolute zero"):
		Run.counters.frostHits += 1
		if Run.counters.frostHits % 10 == 0:
			Run.ring(e.x, e.y, 90, C("frost"), .5)
			for o in Run.enemies_near(e.x, e.y, 90): freeze_e(o, 1.5)
	if hm.call("steel", "Lodestone"):
		for o in Run.enemies_near(e.x, e.y, 110):
			if o != e: shove(o, (e.x - o.x) * 3, (e.y - o.y) * 3)
	if hm.call("steel", "Guillotine") and e.tier != "boss" and e.hp > 0 and e.hp < e.max * .15:
		e.hp = 0
		Run.txt(e.x, e.y - 30, "Executed", C("steel"), true)
	if hm.call("plant", "Creep"):
		var o := Run.nearest_enemy(e.x, e.y, 110, [e])
		if o:
			Run.line(e.x, e.y, o.x, o.y, C("plant"), 2)
			root_e(o, 1.2)
	if e.st.water > 0 and hm.call("lightning", "Arc flash"):
		for o in Run.E:
			if o != e and o.hp > 0 and o.st.water > 0 and Vector2(o.x - e.x, o.y - e.y).length() < 160:
				Run.line(e.x, e.y, o.x, o.y, C("lightning"), 2)
				deal(o, done * .3, C("lightning"), true)
	if hm.call("sand", "Dust"):
		for o in Run.enemies_near(e.x, e.y, 60):
			if o != e: o.st.sand = maxf(o.st.sand, 2)
	if hm.call("steam", "Whiteout"):
		for o in Run.enemies_near(e.x, e.y, 70):
			if o != e: apply_status(o, "steam", done * .5, mods, true, Run.P.x, Run.P.y)
	if hm.call("steam", "Cloudburst"):
		Run.counters.steamHits += 1
		if Run.counters.steamHits % 6 == 0:
			Run.ring(e.x, e.y, 90, C("steam"), .5)
			for o in Run.enemies_near(e.x, e.y, 90):
				deal(o, base * .8 * (1 + mods.dmg), C("steam"), true)
				o.st.steam = maxf(o.st.steam, 3)
				o.steam_dps = maxf(o.steam_dps, e.steam_dps)
	if e.st.sand > 0 and M("sand", "Erosion"): e.erode = minf(.3, e.erode + .05)
	if e.st.plant > 0 and M("plant", "Sap"): Run.P.hp = minf(Run.P.max, Run.P.hp + Run.P.max * .01)


# ---------- creature magic hitting you (v0.51 brings the creatures that cast it) ----------
## Facing derived magic only teaches the basics: its real growth comes from practice once it is understood.
const FACING_CAP := 2

static func learn_by_facing(id: String, amount: float) -> void:
	# (blows and arrows have no element, and their forms are no magic)
	if not Magic.ALL_IDS.has(id): return
	Rules.reveal(id)
	if Magic.def(id).kind == "derived" and not Rules.unlocked(id) and Rules.level_of(id) >= FACING_CAP: return
	Rules.gain(id, amount)


static func _face_form(who: String, form, k: float) -> void:
	if not form: return
	learn_by_facing(form, k)
	var as_ := Bestiary.like(who, form)
	if as_ != "": learn_by_facing(as_, k * BestiaryData.LIKE)


## Creature magic stopped by your shield (who: the creature's id, for the bestiary; also below). A block in the shield's first 0.2 seconds is a perfect block.
static func blocked(el: String, form, who := "", from := {}) -> void:
	var s := Shields.which()
	var perfect: bool = s.age <= ShieldData.PERFECT and not s.get("echo", false)
	Bestiary.faced(who, el, form, BestiaryData.PERFECT if perfect else BestiaryData.DODGE)
	var k := 3 * (1.5 if perfect else 1.0) * (1 + Rules.char_stat("dodgeLearn") + Rules.race_fx("dodgeLearn"))
	learn_by_facing(el, k)
	_face_form(who, form, k)
	Run.P.mana = minf(Run.P.max_mana, Run.P.mana + Rules.char_stat("reflex") + (3 if M("shield", "Absorb") else 0))
	if M("shield", "Retort"): Run.retort = true
	if perfect and M("shield", "Sanctuary"): Run.sanct = 3
	var at := Shields.o(s)
	Run.txt(at.x, at.y - 26, "Perfect block" if perfect else "Blocked", "#ffd76a" if perfect else "#cfe", perfect)
	Shields.block(el, form, who, from, perfect, s)


static func hit_player(dmg: float, el: String, form, from: Dictionary) -> void:
	var P := Run.P
	if P.hp <= 0 or Sled.busy() or not Storeys.reaches(int(from.get("storey", P.storey)), P): return      # (on another floor of the house)
	if Rest.stops(from): return Rest.knock(from)
	if not Run.BARRIERS.is_empty() and Barriers.stops(dmg, form, from): return
	# Dashing through creature magic counts as dodging it (at most once per 0.2 s).
	if P.iframes > 0:
		if Run.time - _dash_dodge_at > .2:
			_dash_dodge_at = Run.time
			dodged(el, form, true, from.get("who", ""))
		return
	if Shields.guarded(from): return
	# (those that go round you; of a master's great blow, half)
	if not Run.RINGS.is_empty():
		dmg *= Rings.takes(dmg, form, from)
		if dmg <= 0: return
	if not Run.ARMS.is_empty() and Armours.takes(dmg, from) <= 0: return
	# Elements work the same on you, but softer: earth hits 15% harder, and water crashes at 3 layers for 25% more.
	if el == "earth": dmg *= 1.15
	# from higher ground, harder (v0.68)
	if Heights.has(Run.zone): dmg *= Heights.adv(float(from.get("lv", 0.0)), Storeys.height(P)) if from.has("lv") else 1.0
	var crash: bool = el == "water" and P.st.water > 0 and P.soak >= 3
	if crash:
		dmg *= 1.25
		P.soak = 0
		Run.txt(P.x, P.y - 30, "Crash", C("water"), true)
		Run.ring(P.x, P.y, 40, C("water"), .35)
	if P.st.wind > 0: dmg += P.wind_dmg
	Armours.spared = 0.0
	var done := deal(P, dmg, C(el), false)
	# (your armour has taken it: no harm, and nothing on you, but you have faced it all the same)
	if done <= 0 and Armours.spared > 0:
		Bestiary.faced(from.get("who", ""), el, form, BestiaryData.HIT)
		Bestiary.touched(from)
		Rest.struck()
		if el == "": return
		learn_by_facing(el, 1.5 * (1 + Rules.race_fx("hitLearn")))
		_face_form(from.get("who", ""), form, 1.5 * (1 + Rules.race_fx("hitLearn")))
		return
	if done > 0:
		Sound.play("hurt", P.position)
		Shields.streak = 0
		Bestiary.last_foe = from.get("who", "")
		Bestiary.faced(Bestiary.last_foe, el, form, BestiaryData.HIT)
		Bestiary.touched(from)
		Artifacts.chill(from)
		Adventurers.struck()
		Rest.struck()
	if done <= 0 or el == "": return
	apply_status(P, el, done, null, false, from.x, from.y)
	# Facing magic teaches it, even magic you cannot cast yet.
	var k := 1.5 * (1 + Rules.race_fx("hitLearn"))
	learn_by_facing(el, k)
	_face_form(from.get("who", ""), form, k)


## Creature magic that narrowly missed: dodging teaches more than being hit. Perfect: dashed through it (50% more).
static func dodged(el: String, form, perfect := false, who := "") -> void:
	if Rest.walled(): return      # (nobody dodges anything sitting behind a wall)
	Bestiary.faced(who, el, form, BestiaryData.PERFECT if perfect else BestiaryData.DODGE)
	var k := 3 * (1.5 if perfect else 1.0) * (1 + Rules.char_stat("dodgeLearn") + Rules.race_fx("dodgeLearn"))
	Run.P.mana = minf(Run.P.max_mana, Run.P.mana + Rules.char_stat("reflex"))
	learn_by_facing(el, k)
	_face_form(who, form, k)
	if perfect: Smoke.puff()
	Run.txt(Run.P.x, Run.P.y - 22, "Perfect dodge" if perfect else "Dodged", "#ffd76a" if perfect else "#cfe", perfect)


## Lava burns whoever stands in it: 8% of their health every half second and a burn on top.
## Fire creatures and bosses take a quarter of that. Dashing over it is safe. Pushing creatures in is fair play.
static func lava_burn(t: Body, dt: float, zone: Zone) -> void:
	if t.hp <= 0 or not zone.in_lava(t.position) or (t.team == "player" and Run.P.iframes > 0):
		t.lava_t = maxf(0, t.lava_t - dt)
		return
	t.lava_t -= dt
	if t.lava_t > 0: return
	t.lava_t = .5
	var k := .08
	if t.team != "player":
		var e: Enemy = t
		if e.def.attacks.any(func(a): return a.el == "fire"): k *= .25
		if e.tier == "boss": k *= .25
	var done := deal(t, t.max * k, C("fire"), false)
	if done > 0:
		apply_status(t, "fire", done, null, false, t.x, t.y)
		Run.ring(t.x, t.y, t.r + 10, "#ff7a2a", .25)
	if t.team == "player" and done > 0 and Run.time - _lava_warn_at > 6:
		_lava_warn_at = Run.time
		Run.txt(t.x, t.y - 34, "Lava!", "#ff7a2a", true)


# ---------- deaths ----------
static func enemy_died(e: Enemy) -> void:
	Save.d.kills += 1
	Bestiary.fell(e)
	Armours.fell(e)
	Witch.fell(e)
	Porter.fell(e)
	Nest.fell(e)
	Adventurers.fell(e)
	if ForgeFoes.is_it(e): ForgeFoes.died(e)
	if WaterFoes.is_it(e): WaterFoes.drop(e)
	if NightFoes.is_it(e): NightFoes.died(e)
	Sound.play("die", e.position)
	var diff: int = Save.d.lvl - e.lvl
	var scale := .3 if diff > 3 else (.7 if diff > 1 else 1.0)
	Rules.gain_char_xp(roundi(e.def.xp * (1 + e.lvl * .35) * scale * (2.5 if e.tier == "elite" else 1.0)))
	Run.ring(e.x, e.y, e.r + 8, e.def.c, .3)
	Quests.kill(e)
	Guild.on_death(e)
	Bandits.camp_check(e)
	if e.tier == "boss": Run.boss_down[e.def.id] = true
	for id in WorldData.SEALS:
		var seal: Dictionary = WorldData.SEALS[id]
		if seal.boss != e.def.id: continue
		if not Save.d.seals.has(id):
			Save.d.seals.append(id)
			Rules.gain(seal.el, 150)
			Run.toast(TranslationServer.translate("{name} earned: {desc}").format({"name": TranslationServer.translate(seal.name), "desc": TranslationServer.translate(seal.desc)}), Color("#ffd76a"))
			Run.toast(TranslationServer.translate("A surge of {el} understanding.").format({"el": TranslationServer.translate(MagicData.ELEMENTS[seal.el].name).to_lower()}), C(seal.el))
		else: Rules.gain(seal.el, 35)
		Save.save()
	var near := func(r: float) -> Array: return Run.enemies_near(e.x, e.y, r).filter(func(o): return o != e)
	var ref := maxf(10, e.max * .08)
	if e.st.fire > 0 and M("fire", "Combustion"): explode(e)
	if e.st.fire > 0 and _seal("embers"):
		var o := Run.nearest_enemy(e.x, e.y, 160, [e])
		if o:
			Run.line(e.x, e.y, o.x, o.y, C("fire"), 2)
			o.st.fire = maxf(o.st.fire, 3)
			o.burn_dps = maxf(o.burn_dps, e.burn_dps)
			o.burn_stacks = maxi(1, o.burn_stacks)
	if e.st.earth > 0 and M("earth", "Fault line"):
		var o := Run.nearest_enemy(e.x, e.y, 260, [e])
		if o:
			Run.line(e.x, e.y, o.x, o.y, C("earth"), 8, .4)
			for t in Run.E:
				if t != e and t.hp > 0 and point_near_line(t, e, o): deal(t, ref * 2, C("earth"), true)
	if e.st.plant > 0 and M("plant", "Bloom"): Run.P.hp = minf(Run.P.max, Run.P.hp + Run.P.max * .04)
	if e.st.steam > 0 and M("steam", "Lingering cloud"):
		Run.ring(e.x, e.y, 80, C("steam"))
		for o in near.call(80):
			o.st.steam = maxf(o.st.steam, 3)
			o.steam_dps = maxf(o.steam_dps, e.steam_dps)
	if e.st.sand > 0 and M("sand", "Sandglass"):
		Run.ring(e.x, e.y, 100, C("sand"))
		for o in near.call(100): o.st.sand = maxf(o.st.sand, 2)
	if e.st.lightning > 0 and M("lightning", "Discharge"):
		Run.ring(e.x, e.y, 75, C("lightning"), .4)
		for o in near.call(75): deal(o, ref * 2, C("lightning"), true)
	if e.st.water > 0 and M("water", "Healing tide"): Run.P.hp = minf(Run.P.max, Run.P.hp + Run.P.max * .03)
	if e.st.water > 0 and M("water", "Riptide"):
		Run.ring(e.x, e.y, 90, C("water"))
		for o in near.call(90): o.st.water = maxf(o.st.water, 4)
	if e.st.plant > 0 and M("plant", "Spores"):
		Run.ring(e.x, e.y, 90, C("plant"))
		for o in near.call(90): root_e(o, 1.5)
	if e.st.plant > 0 and M("plant", "Grove"): Run.SU.append({"kind": "sapling", "x": e.x, "y": e.y, "t": 8.0, "el": "plant", "dmg": ref, "cd": 0.0})
	if e.frozen > 0 and M("frost", "Glacial"):
		Run.ring(e.x, e.y, 75, C("frost"))
		for o in near.call(75): deal(o, ref * 2, C("frost"), true)
	if e.st.steel > 0 and M("steel", "Bladestorm"):
		for i in 4:
			var a := i * PI / 2 + PI / 4
			Run.PR.append(Spells.proj({"x": e.x, "y": e.y, "vx": cos(a) * 420, "vy": sin(a) * 420, "life": .7, "el": "steel", "form": "orb", "dmg": ref * 1.5, "r": 5.0, "pierce": 1, "hit": [e], "child": true}))


## A burning creature bursts, burning damage around it.
static func explode(e: Enemy) -> void:
	var ref := maxf(10, e.max * .08)
	Run.ring(e.x, e.y, 70, C("fire"), .4)
	Run.txt(e.x, e.y - 30, "Combustion", C("fire"), true)
	for o in Run.enemies_near(e.x, e.y, 70):
		if o != e: deal(o, e.burn_dps * e.burn_stacks * 2 + ref, C("fire"), true)


static func point_near_line(t: Body, a: Body, b: Body) -> bool:
	var dx := b.x - a.x
	var dy := b.y - a.y
	var L := Vector2(dx, dy).length()
	if L == 0: L = 1
	var u := ((t.x - a.x) * dx + (t.y - a.y) * dy) / (L * L)
	var d := absf((t.x - a.x) * dy - (t.y - a.y) * dx) / L
	return u >= 0 and u <= 1.1 and d < 22 + t.r


# ---------- per-frame status upkeep ----------
static func tick_status(t: Body, dt: float, by_player_milestones: bool) -> void:
	t.held = maxf(0, t.held - dt)
	var burning: bool = t.st.fire > 0
	if burning: t.hp -= t.burn_dps * t.burn_stacks * dt * (taken_mult(t, true) if t.team == "enemy" else 1.0)
	if t.st.plant > 0 and t.root_dps > 0: t.hp -= t.root_dps * dt
	if t.st.steam > 0: t.hp -= t.steam_dps * dt
	if t.st.steel > 0: t.hp -= t.bleed_dps * dt
	else: t.bleed_dps = 0
	if t.st.sand > 0: t.hp -= t.sand_dps * dt
	else: t.erode = 0
	if t.frozen > 0 and by_player_milestones and M("frost", "Frostbite"): t.hp -= maxf(4, t.max * .03) * dt
	var quick: float = HearthData.FRESH if t.team == "player" and Hearth.gift("water") else 1.0
	for k in t.st: t.st[k] = maxf(0, t.st[k] - dt * quick * (Auras.dry(t) if k == "fire" else 1.0))
	# When burning runs out, stacks fall off one per second instead of all at once.
	if burning and t.st.fire <= 0 and t.burn_stacks > 1:
		t.burn_stacks -= 1
		t.st.fire = 1.0
	if burning and t.st.fire <= 0 and t.team == "enemy" and t.hp > 0 and by_player_milestones and M("fire", "Embers"):
		# Burning that runs out jumps to two nearby creatures.
		var got := 0
		for o in Run.E:
			if got >= 2: break
			if o != t and o.hp > 0 and o.st.fire <= 0 and Vector2(o.x - t.x, o.y - t.y).length() < 120:
				Run.line(t.x, t.y, o.x, o.y, C("fire"), 2)
				o.st.fire = 3.0
				o.burn_dps = t.burn_dps
				o.burn_stacks = 1
				got += 1
	if t.st.fire <= 0: t.burn_stacks = 0
	if t is Enemy and not t.cc_res.is_empty():
		var c: Dictionary = MagicData.CONTROL[t.tier]
		for k in MagicData.CC_KINDS: t.cc_res[k] = maxf(0, t.cc_res[k] - c.decay * dt)
	t.stun_cd = maxf(0, t.stun_cd - dt)
	t.stun = maxf(0, t.stun - dt)
	t.frozen = maxf(0, t.frozen - dt)
	t.web = maxf(0, t.web - dt)


static func tick_world_effects(dt: float) -> void:
	_wild_t += dt
	_storm_t += dt
	if _wild_t >= 2:
		_wild_t = 0
		if M("fire", "Wildfire"):
			for e in Run.E.filter(func(e): return e.hp > 0 and e.st.fire > 0):
				for o in Run.E:
					if o != e and o.hp > 0 and o.st.fire <= 0 and Vector2(o.x - e.x, o.y - e.y).length() < 110:
						Run.line(e.x, e.y, o.x, o.y, C("fire"), 2)
						o.st.fire = 3.0
						o.burn_dps = e.burn_dps
						o.burn_stacks = 1
						break
	if _storm_t >= 1:
		_storm_t = 0
		if M("lightning", "Storm"):
			var sh := Run.E.filter(func(e): return e.hp > 0 and e.st.lightning > 0)
			for i in sh.size():
				for j in range(i + 1, sh.size()):
					var a: Enemy = sh[i]
					var b: Enemy = sh[j]
					if Vector2(a.x - b.x, a.y - b.y).length() < 110:
						Run.line(a.x, a.y, b.x, b.y, C("lightning"), 2)
						deal(a, maxf(4, a.max * .03), C("lightning"), true)
						deal(b, maxf(4, b.max * .03), C("lightning"), true)

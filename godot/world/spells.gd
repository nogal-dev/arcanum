class_name Spells
## Casting: every form, held forms, projectiles and their impacts, traps, waves, ground zones and element signatures.
## The browser's spells.ts, line by line, with the same names in snake_case. Spell objects are plain dictionaries in
## Run's lists (PR, TR, WV, ZN, SU), as in the browser, so both versions can be compared step by step; the effects
## layer draws them.
##
## GDScript lambdas copy the local variables they capture, so magic that unfolds over several frames (lances, rings,
## chains) keeps its changing state in a dictionary `s`, which all its steps share.

const ZERO := {"dmg": 0.0, "area": 0.0, "cdr": 0.0, "range": 0.0, "speed": 0.0, "crit": 0.0, "mana": 0.0, "statusDur": 0.0, "statusStr": 0.0, "vsStatus": 0.0, "combo": 0.0}
## Time between the steps of magic that travels (lances, rings).
const STEP := 1.0 / 60
## Zones left on the ground by element signatures: radius and seconds.
const ZONE_SIZE := {"whirl": [95, 1.4], "cloud": [85, 3], "ice": [75, 4], "seed": [75, 1.8], "steam": [80, 3.5], "dust": [60, 1.3], "puff": [50, 1.5], "flame": [0, 2], "vines": [0, 3], "steamwall": [0, 2],
	# left by the Trail rune (v0.69)
	"embers": [70, 3], "mud": [80, 3.5], "static": [75, 3], "blades": [65, 3]}

static var orb_count := 0
## The Step rune's own cooldown (v0.69).
static var step_cd := 0.0
static var web_id := 1


static func M(id: String, n: String) -> bool: return Rules.mile(id, n)
static func C(el: String) -> Color: return Color(MagicData.ELEMENTS[el].c)
static func _dist(a: Vector2, b: Vector2) -> float: return a.distance_to(b)


## Is element milestone n of x active for a spell of element el, as its own element or carried by its infusion?
static func carried(el: String, mods: Dictionary, x: String, n: String) -> bool:
	return (el == x and M(x, n)) or (mods.get("inf") == x and mods.get("carry", []).has(n) and M(x, n))


## A projectile with every field filled (the browser's Proj).
## An overcrit chimes as it leaves you; a double overcrit higher and louder (v0.76).
static func overcrit_sound(tier: int) -> void:
	Sound.play("overcrit", Run.P.position, 0.0 if tier < 3 else 3.0, 1.0 if tier < 3 else 1.3)


## A projectile lands: an orb bursts as its element does (OrbFX), the rest leave a ring.
static func _seen(p: Dictionary, at: Vector2, r: float, life: float, who = null) -> void:
	if p.get("look", "") == "ink": return WaterFoes.splash(at)
	if p.form != "orb" or not OrbFX.LASTS.has(p.el) or p.get("look", "") != "":
		Run.ring(at.x, at.y, r, C(p.el), life)
		return
	var usual: float = MagicData.ORB_SIG[p.el].r
	var reach: float = 0.0
	if who != null: reach = p.cone * (1 + p.mods.area) * (1.6 if p.big else 1.0) if p.cone and p.mods != null else p.sr
	OrbFX.burst(p.el, at, atan2(p.vy, p.vx), p.r / usual * (.75 if p.child else 1.0), reach if p.el in ["fire", "water"] else 0.0, who, int(Run.fx_ctx.get("tier", 0)))


## The look a spell object casts on its rings and lines: its critical tier and element (yours only).
static func ctx_of(o: Dictionary) -> Dictionary:
	var m = o.get("mods")
	if o.get("team", "player") == "enemy" or not (m is Dictionary) or int(m.get("tier", 0)) <= 0: return {}
	return {"tier": int(m.tier), "el": o.el}


static func proj(o: Dictionary) -> Dictionary:
	var p := {"team": "player", "x": 0.0, "y": 0.0, "vx": 0.0, "vy": 0.0, "life": 1.0, "el": "fire", "form": "orb", "dmg": 0.0, "r": 6.0,
		"pierce": 0, "hit": [], "child": false, "bounce": 0, "homing": false, "mods": null, "near": 9e9, "fall": 1.0, "scatter": -1.0,
		"splitImpact": false, "sr": 0.0, "wall": 0, "spct": null, "knock": 0.0, "stun": 0.0, "chain": 0.0, "zone": null, "zoned": false,
		"big": false, "cone": 0.0, "chill": 0.0}
	p.merge(o, true)
	return p


## Cooldown in seconds for a slot's spell, after cooldown recovery.
static func cooldown_of(el: String, form: String) -> float:
	var m := Rules.mods_for(el, form)
	var cd: float = MagicData.FORM_BASE[form].cd / (1 + m.cdr) * (RuneData.ECHO_CD if Runes.has(el, form, "resonance") else 1.0)
	if form == "orb" and M("orb", "Rapid"): cd *= .75
	if form == "shield" and M("shield", "Quick"): cd *= .7
	return cd


static func _mods_of_slot(i: int, el: String, form: String) -> Dictionary:
	var mods := Rules.mods_for(el, form)
	var infusion = Rules.slot_infusion(i)
	if infusion:
		mods.inf = infusion.inf
		mods.carry = infusion.carry
	# the runes inscribed on this spell (v0.69); Inversion turns the element's pace around
	mods.runes = Runes.on(el, form)
	if mods.runes.has("inversion"): mods.speed = (1 + mods.speed) * Runes.pace(el) - 1
	return mods


## Cast the spell in slot i toward (tx, ty) in world space.
static func cast_slot(i: int, tx: float, ty: float) -> void:
	var slot: Dictionary = Save.d.slots[i]
	var P := Run.P
	# No casting while your shield is up.
	if slot.el == null or slot.form == null or Run.cds[i] > 0 or P.stun > 0 or P.frozen > 0 or Run.shield.t > 0: return
	var el: String = slot.el
	var form: String = slot.form
	if not Rules.unlocked(el) or not Rules.unlocked(form) or MagicData.HELD.has(form): return
	Hunts.cast(el)
	Deaf.cast(el)
	Run.gem_el = el
	Run.cast_on_book(form, i)
	var mods := _mods_of_slot(i, el, form)
	mods.range += Heights.reach(Run.zone, Run.P.position, Run.P.aim) + Peaks.reach(Run.P.position, Run.P.aim)  # higher ground reaches farther (v0.68), and so does the wind behind it (v0.141)
	# A cast-level milestone runs if it is the spell's own element, or one its infusion carries.
	var em := func(x: String, n: String) -> bool: return carried(el, mods, x, n)
	if Rules.char_stat("overflow") > 0 and P.mana >= P.max_mana * .9: mods.dmg += Rules.char_stat("overflow")
	var surge: bool = em.call("lightning", "Surge") and (Run.counters.lightningCasts + 1) % 5 == 0
	var free: bool = surge or (Rules.char_stat("tempo") > 0 and (Run.counters.tempoCasts + 1) % 4 == 0)
	var fb: Dictionary = MagicData.FORM_BASE[form]
	var cost: float = fb.mana * maxf(.2, 1 + mods.mana) * (.7 if em.call("plant", "Photosynthesis") else 1.0)
	# (on the heartbeat's beat it costs nothing: your cooldowns go on as ever)
	var gift: bool = not free and Artifacts.free_cast()
	if not free and not gift and P.mana < cost: return
	Run.counters.tempoCasts += 1
	if el == "lightning" or mods.get("inf") == "lightning": Run.counters.lightningCasts += 1
	if not free and not gift: P.mana -= cost
	Run.cds[i] = 0.0 if free else cooldown_of(el, form)
	Sound.play("cast", P.position)
	# Casting teaches only in a fight, and never in the safe village (troubles teach on their own).
	if Run.fight > 0 and not Run.safe():
		Rules.gain(el, 1)
		Rules.gain(form, 1)
	if Rules.landmark("converge"):
		Run.counters.convergeCasts += 1
		if Run.counters.convergeCasts % 6 == 0: Run.converge = .6

	if el == "sand" or mods.get("inf") == "sand":
		Run.counters.sandCasts += 1
		if Run.counters.sandCasts % 8 == 0:
			if em.call("sand", "Dust devil"): Run.SU.append({"kind": "tornado", "x": tx, "y": ty, "t": 4.0, "el": "sand", "dmg": fb.dmg * .35 * (1 + mods.dmg), "cd": 0.0})
			if em.call("sand", "Dune"):
				var a := atan2(ty - P.y, tx - P.x)
				Run.WV.append(wave({"x": P.x, "y": P.y, "dx": cos(a), "dy": sin(a), "max": 360.0, "w": 70.0, "el": "sand", "dmg": float(MagicData.FORM_BASE.wave.dmg), "mods": mods, "push": true}))
	if el == "wind" or mods.get("inf") == "wind":
		if em.call("wind", "Gale"): mods.speed += .25
		if em.call("wind", "Tailwind"): P.speed_buff = 2
		if em.call("wind", "Draft"):
			for j in 4:
				if j != i: Run.cds[j] = maxf(0, Run.cds[j] - .2)
		Run.counters.windCasts += 1
		var tenth: bool = Run.counters.windCasts % 10 == 0
		if tenth and em.call("wind", "Cyclone"): Run.SU.append({"kind": "tornado", "x": tx, "y": ty, "t": 4.0, "el": "wind", "dmg": fb.dmg * .35 * (1 + mods.dmg), "cd": 0.0})
		if tenth and em.call("wind", "Tempest"):
			Run.ring(P.x, P.y, 170, C("wind"), .5)
			for e in Run.enemies_near(P.x, P.y, 170):
				Combat.hit_enemy(e, fb.dmg * 2, "wind", mods, {"no_proc": true})
				var v := Vector2(e.x - P.x, e.y - P.y)
				var d := v.length() if v.length() > 0 else 1.0
				Combat.shove(e, v.x / d * 420, v.y / d * 420)
	if Run.retort and form != "shield":
		mods.dmg += .3
		Run.retort = false
	# The critical tier is rolled now, for the whole cast (owner, 21 December): every enemy this cast reaches takes
	# the same tier, and later the spell itself will show it. Forms that strike many keep less of the chance.
	mods.tier = Combat.crit_tier(Combat.crit_chance(mods, form))
	if mods.tier >= 2: overcrit_sound(mods.tier)
	var base: float = fb.dmg
	var rn: Array = mods.runes
	# Seeking: a lance bends toward an enemy near your aim (v0.69)
	if rn.has("seeking") and form == "lance":
		var a := _seek_aim(P.position, atan2(ty - P.y, tx - P.x), 300 * (1 + mods.range))
		tx = P.x + cos(a) * 100
		ty = P.y + sin(a) * 100
	# Distance: a nova or a wave starts where you aim
	if rn.has("distance") and form in ["nova", "wave"]: mods.at = far_point(Vector2(tx, ty), mods)
	var cast := func(b: float):
		if rn.has("gemini") and Runes.fits("gemini", form): _twin(form, el, b * RuneData.TWIN_K, mods, tx, ty)
		else: _form(form, el, b, mods, tx, ty)
	Run.fx_ctx = {"tier": mods.tier, "el": el}
	cast.call(base)
	# Resonance: it sounds again a second later, where you aimed, at half strength
	if rn.has("resonance") and Runes.fits("resonance", form): Run.after(RuneData.ECHO_T, func(): cast.call(base * RuneData.ECHO_K))
	Run.fx_ctx = {}


static func _form(form: String, el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	match form:
		"shield": _shield(el, base, mods, tx, ty)
		"orb": _orb(el, base, mods, tx, ty)
		"lance": _lance(el, base, mods, tx, ty)
		"nova": _nova_cast(el, base, mods)
		"chain": _chain(el, base, mods, tx, ty)
		"trap": _trap(el, base, mods, tx, ty)
		"wave": _wave(el, base, mods, tx, ty)


# ---------- runes (v0.69) ----------
## Gemini: two at once. A V for what flies, two first targets for a chain, two traps side by side.
static func _twin(form: String, el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	var P := Run.P
	var v := Vector2(tx - P.x, ty - P.y)
	match form:
		"chain":
			var e1 := Run.nearest_enemy(tx, ty, 160)
			var e2 := Run.nearest_enemy(tx, ty, 320, [e1] if e1 else [])
			_form(form, el, base, mods, tx, ty)
			if e2: _form(form, el, base, mods, e2.x, e2.y)
		"trap":
			var n := Vector2(-v.y, v.x).normalized() * RuneData.TWIN_OFF
			_form(form, el, base, mods, tx + n.x, ty + n.y)
			_form(form, el, base, mods, tx - n.x, ty - n.y)
		_:
			for s: float in [-1.0, 1.0]:
				var w := v.rotated(s * RuneData.TWIN_A)
				_form(form, el, base, mods, P.x + w.x, P.y + w.y)


## Seeking: the angle toward the enemy nearest your aim within the cone, or your aim if none.
static func _seek_aim(from: Vector2, a: float, reach: float) -> float:
	var best := a
	var bd := RuneData.SEEK_CONE
	for e in Run.E:
		if e.hp <= 0 or e.trouble != "" or from.distance_to(e.position) > reach or not Storeys.reaches(Run.P.storey, e): continue
		var d := absf(wrapf(atan2(e.y - from.y, e.x - from.x) - a, -PI, PI))
		if d < bd:
			bd = d
			best = atan2(e.y - from.y, e.x - from.x)
	return best


## Distance: the point a form starts at, toward your aim and no further than RuneData.FAR.
static func far_point(aim: Vector2, mods: Dictionary) -> Vector2:
	var P := Run.P
	var v := aim - P.position
	var mx: float = RuneData.FAR * (1 + mods.get("range", 0.0))
	return P.position + (v.limit_length(mx) if v.length() > 0 else Vector2.ZERO)


## Trail: the spell's element left on the ground where it ended.
static func trail(el: String, mods, x: float, y: float) -> void:
	if mods == null or not mods.get("runes", []).has("trail"): return
	var kind: String = RuneData.TRAIL.get(el, "puff")
	var dmg: float = MagicData.FORM_BASE.orb.dmg * (1 + mods.get("dmg", 0.0))
	if kind == "gust":
		Run.SU.append({"kind": "tornado", "x": x, "y": y, "t": 2.5, "el": el, "dmg": dmg * .25, "cd": 0.0})
		return
	var sz: Array = ZONE_SIZE[kind]
	Run.ZN.append({"kind": kind, "x": x, "y": y, "r": sz[0] * (1 + mods.get("area", 0.0)), "t": 0.0, "life": float(sz[1]), "cd": 0.0, "el": el, "dmg": dmg, "mods": lingering(mods), "got": []})


## Step: you go where the spell landed, if you can stand there (once every RuneData.STEP_CD seconds).
## Step (v0.69, v0.70 only on a target): beside what the spell hit, on your side of it. Walls and spent spells don't count.
static func step_by(mods, t) -> void:
	if t == null or not is_instance_valid(t): return
	step_to(mods, t.position + (Run.P.position - t.position).limit_length(t.r + Run.P.r + 6))


static func step_to(mods, at: Vector2) -> void:
	if mods == null or not mods.get("runes", []).has("step") or step_cd > 0: return
	var P := Run.P
	var z := Run.zone
	# where it landed, or the nearest free ground back toward you (an orb stopped by a rock leaves you beside it)
	var back := (P.position - at).normalized() * 8
	var ok := false
	for i in 12:
		if at.x >= P.r and at.y >= P.r and at.x <= z.size.x - P.r and at.y <= z.size.y - P.r and not z.bad_step(at, P.r):
			ok = true
			break
		at += back
	if not ok: return
	step_cd = RuneData.STEP_CD
	Run.ring(P.x, P.y, 26, "#e8e4ff", .3)
	P.position = at
	P.kx = 0
	P.ky = 0
	Run.ring(at.x, at.y, 30, "#e8e4ff", .35)


# ---------- zones left on the ground by element signatures ----------
static func spawn_zone(p: Dictionary, x: float, y: float) -> void:
	var sz: Array = ZONE_SIZE[p.zone]
	var mods: Dictionary = p.mods if p.mods != null else ZERO
	Run.ZN.append({"kind": p.zone, "x": x, "y": y, "r": sz[0] * (1 + mods.area) * (1.5 if p.big else 1.0), "t": 0.0, "life": float(sz[1]), "cd": 0.0, "el": p.el, "dmg": p.dmg, "mods": lingering(mods)})


## What ground left behind keeps of a cast's mods: not its critical tier, which each tick rolls on its own.
static func lingering(mods: Dictionary) -> Dictionary:
	if not mods.has("tier"): return mods
	var m := mods.duplicate()
	m.erase("tier")
	return m


static func update_zones(dt: float) -> void:
	for z in Run.ZN:
		Storeys.acting = z.get("storey", -1)
		z.t += dt
		z.cd -= dt
		var inside: Array = Run.enemies_near(z.x, z.y, z.r) if not z.has("x2") else []
		var tick: bool = z.cd <= 0
		if tick: z.cd = .25 if z.kind == "ice" else (.4 if z.kind == "flame" else .5)
		match z.kind:
			"whirl":
				# drags everything toward the middle, and soaks it
				for e in inside:
					if e.trouble != "": continue
					var v := Vector2(z.x - e.x, z.y - e.y)
					var d := v.length() if v.length() > 0 else 1.0
					var k := 520 * dt * 6
					Combat.shove(e, v.x / d * k, v.y / d * k, dt)
				if tick:
					for e in inside: Combat.hit_enemy(e, z.dmg * .1, z.el, z.mods, {"no_proc": true})
			"cloud":
				for e in inside: e.held = maxf(e.held, .35 * Combat.control(e, "root", dt))
				if tick:
					for e in inside: Combat.hit_enemy(e, z.dmg * .06, z.el, z.mods, {"no_proc": true})
			"ice":
				if tick:
					for e in inside:
						e.ice_t += .25
						if e.ice_t >= 1.5:
							e.ice_t = 0
							Combat.freeze_e(e, 1)
							Run.ring(e.x, e.y, e.r + 8, "#dff4ff", .3)
						if fmod(e.ice_t, .5) < .01: Combat.hit_enemy(e, z.dmg * .05, z.el, z.mods, {"no_proc": true})
			"seed":
				# a moment later, roots burst out and hold everything around
				if not z.get("sprout", false) and z.t >= .7:
					z.sprout = true
					Run.ring(z.x, z.y, z.r, C("plant"), .4)
					for e in inside:
						Combat.hit_enemy(e, z.dmg * .3, z.el, z.mods, {"no_proc": true})
						Combat.root_e(e, 1.8)
			"steam":
				if tick:
					for e in inside: Combat.hit_enemy(e, z.dmg * .22, z.el, z.mods, {"no_proc": true})
			"flame", "steamwall", "vines":
				# a strip along a lance's line: who stands on it?
				var on := Run.E.filter(func(e): return e.hp > 0 and Storeys.reaches(Storeys.yours_now(), e) and Hits.along(e, z.x, z.y, z.x2, z.y2, z.w) >= 0)
				if z.kind == "vines":
					for e in on:
						if not z.got.has(e):
							z.got.append(e)
							if e.trouble == "": Combat.root_e(e, 1)
							Combat.hit_enemy(e, z.dmg * .15, z.el, z.mods, {"no_proc": true, "no_status": true})
				elif tick:
					for e in on: Combat.hit_enemy(e, z.dmg * .15, z.el, z.mods, {"no_proc": true})
			"dust":
				# a light puff: the sand status slows them a little while they stand in it
				if tick:
					for e in inside: Combat.hit_enemy(e, z.dmg * .04, z.el, z.mods, {"no_proc": true})
			"puff":
				if tick:
					for e in inside: Combat.hit_enemy(e, z.dmg * .12, z.el, z.mods, {"no_proc": true})
			# left by the Trail rune (v0.69)
			"embers":
				if tick:
					for e in inside: Combat.hit_enemy(e, z.dmg * .12, z.el, z.mods, {"no_proc": true})
			"mud":
				# sticky ground: whoever stands in it is held back
				for e in inside:
					if e.trouble == "": e.held = maxf(e.held, .2 * Combat.control(e, "root", dt))
				if tick:
					for e in inside: Combat.hit_enemy(e, z.dmg * .04, z.el, z.mods, {"no_proc": true, "no_status": true})
			"static":
				# a spark jumps to someone inside now and then
				if tick and not inside.is_empty():
					var e: Enemy = inside[int(Run.rand() * inside.size()) % inside.size()]
					Run.line(z.x, z.y, e.x, e.y, C(z.el), 2, .15)
					Combat.hit_enemy(e, z.dmg * .25, z.el, z.mods, {"no_proc": true})
			"blades":
				# blades in the ground: each creature that steps in is cut once
				for e in inside:
					if not z.got.has(e):
						z.got.append(e)
						Combat.hit_enemy(e, z.dmg * .35, z.el, z.mods, {"no_proc": true})
	Storeys.acting = -1
	Run.ZN = Run.ZN.filter(func(z): return z.t < z.life)


# ---------- the forms ----------
static func _shield(el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	# A short shield in front of you: blocks creature magic from the front, then drops by itself.
	var P := Run.P
	var dur := .6 * (1.5 if M("shield", "Lasting") else 1.0)
	Run.shield = {"t": dur, "total": dur, "age": 0.0, "ang": atan2(ty - P.y, tx - P.x), "half": .95 * (1.4 if M("shield", "Wide") else 1.0) * (1 + mods.area),
		"R": 44.0, "el": el, "mods": mods, "dmg": base * (1 + mods.dmg), "touched": {}}
	for j in 4: release(j)


static func _orb(el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	var P := Run.P
	var a0 := atan2(ty - P.y, tx - P.x)
	var sig: Dictionary = MagicData.ORB_SIG[el]
	var speed: float = 430 * sig.speed * (1 + mods.speed) * (1.3 if M("orb", "Swift") else 1.0)
	var n := 1
	var each := 1.0
	if Rules.merged("orb", 21): n = 6
	elif M("orb", "Barrage"):
		n = 5
		each = .8
	elif M("orb", "Volley"): n = 3
	var bounce := (3 if M("orb", "Bounce") else 1) if M("orb", "Bounce") or M("orb", "Ricochet") else 0
	var fall := .75 if M("orb", "Bounce") and not Rules.merged("orb", 14) else 1.0
	orb_count += 1
	var meteor_every := 4 if Rules.merged("orb", 30) else 6
	var meteor: bool = M("orb", "Meteor") and orb_count % meteor_every == 0
	for k in n:
		var a := a0 + (k - (n - 1) / 2.0) * .14
		Run.PR.append(proj({
			"x": P.x, "y": P.y, "vx": cos(a) * speed, "vy": sin(a) * speed, "life": 520 * (1 + mods.range) / speed,
			"el": el, "form": "orb", "dmg": base * sig.dmg * each * (3 if meteor else 1), "r": (2 if meteor else 1) * sig.r * (1 + mods.area), "mods": mods,
			"pierce": int(sig.get("pierce", 0)) + (1 if M("orb", "Pierce") else 0) + (1 if carried(el, mods, "wind", "Razor") else 0) + (1 if carried(el, mods, "steel", "Piercing") else 0),
			"spct": sig.splashPct, "knock": sig.get("knock", 0.0), "stun": sig.get("stun", 0.0), "chain": sig.get("chain", 0.0), "zone": sig.get("zone"), "big": meteor,
			"cone": sig.get("cone", 0.0), "chill": sig.get("chill", 0.0),
			"bounce": bounce, "fall": fall, "homing": carried(el, mods, "steel", "Magnetic") or mods.get("runes", []).has("seeking"),
			"scatter": .22 if M("orb", "Scatter") else -1.0, "splitImpact": M("orb", "Split"), "sr": (2 if meteor else 1) * sig.splash * (1 + mods.area),
		}))


## The creatures on the line from (x, y) to (x2, y2), nearest its start first. With d0 and d1: only those whose
## distance along it is between them (d1 at the full length L takes the rest).
static func _line_hits(x: float, y: float, x2: float, y2: float, hw: float, d0 := -1.0, d1 := 0.0, L := 0.0) -> Array:
	var out := Run.E.filter(func(e):
		if e.hp <= 0: return false
		var s := Hits.along(e, x, y, x2, y2, hw)
		if s < 0: return false
		return d0 < 0 or (s >= d0 and (s < d1 or d1 >= L)))
	out.sort_custom(func(p, q): return Vector2(p.x - x, p.y - y).length() < Vector2(q.x - x, q.y - y).length())
	return out


static func _lance(el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	if Wireworks.takes(el, mods, Vector2(tx, ty)): return      # (through Yorre's ring, in the wire house)
	var P := Run.P
	var a0 := atan2(ty - P.y, tx - P.x)
	var sd: float = MagicData.LANCE_SIG[el].dmg
	var len: float = 260 * (1 + mods.range) * (1.3 if M("lance", "Reach") else 1.0)
	var hw: float = 14 * (1 + mods.area)
	# The lance grows from your gem toward your aim, hitting each creature as its tip reaches them. Spell speed grows it faster.
	var speed: float = MagicData.TRAVEL.lance * (1 + mods.speed)
	var angles := [-.32, 0.0, .32] if M("lance", "Sweep") else [0.0]
	# Parallel lances: Twin (two at 75%), Triple (three at 55%), both (three at 75%).
	var offs := [-18, 0, 18] if M("lance", "Triple") else ([-13, 13] if M("lance", "Twin") else [0])
	var k := (.6 if M("lance", "Sweep") else 1.0) * (.75 if Rules.merged("lance", 14) else (.55 if M("lance", "Triple") else (.75 if M("lance", "Twin") else 1.0)))
	for j in angles.size():
		var da: float = angles[j]
		Run.after(j * .07, func():
			for o in offs: _fire_lance(el, base, mods, sd, hw, speed, a0 + da, o, k, len))
	if M("lance", "Seeker"):
		var near := Run.E.filter(func(e): return e.hp > 0)
		near.sort_custom(func(p, q): return Vector2(p.x - tx, p.y - ty).length() < Vector2(q.x - tx, q.y - ty).length())
		near = near.slice(1, 3)
		for j in near.size():
			var e: Enemy = near[j]
			Run.after(.1 + j * .08, func(): _fire_lance(el, base, mods, sd, hw, speed, atan2(e.y - P.y, e.x - P.x), 0, .6, Vector2(e.x - P.x, e.y - P.y).length() + 30))


static func _fire_lance(el: String, base: float, mods: Dictionary, sd: float, hw: float, speed: float, a: float, off: float, k: float, L: float) -> void:
	var P := Run.P
	var ca := cos(a)
	var sa := sin(a)
	var x := P.x - sa * off
	var y := P.y + ca * off
	var x2 := x + ca * L
	var y2 := y + sa * L
	var s := {"d": 0.0, "j": 0, "got": []}
	s.strike = func(e: Enemy):
		# steel: each blade further along the line hits harder than the one before
		var j: int = s.j
		var m := (1.25 if j == 0 and M("lance", "Thrust") else 1.0) * (1 + .15 * j if M("lance", "Skewer") else 1.0) * (1 + .2 * j if el == "steel" else 1.0)
		Combat.hit_enemy(e, base * k * sd * m, el, mods, {"form": "lance"})
		if j == 0 and M("lance", "Impale"): Combat.stun_e(e, .6)
		if e.trouble == "":
			if el == "water":
				var tip := maxf(0, L - Vector2(e.x - x, e.y - y).length())
				var f := minf(520, tip * 3.2)
				Combat.shove(e, ca * f, sa * f)
				Crash.fling(e, Crash.FAIR)
			elif el == "wind":
				var d := maxf(0, Vector2(e.x - P.x, e.y - P.y).length() - 70)
				var f := minf(620, d * 3.2)
				Combat.shove(e, -ca * f, -sa * f)
				Crash.fling(e, Crash.FAIR)
			elif el == "frost" and j == 0:
				Combat.freeze_e(e, .6)
				Run.ring(e.x, e.y, e.r + 8, "#dff4ff", .3)
			elif el == "sand" and e.st.sand > 0: e.mag.sand = maxf(e.mag.sand, 2)
			elif el == "earth": Combat.stun_e(e, .5)
		s.j += 1
	# once the lance has reached its full length
	s.finish = func():
		Sight.noise(Vector2(x2, y2), el)
		if el == "lightning":
			# forks at the tip, to up to two more creatures nearby
			var done: Array = s.got.duplicate()
			for f in 2:
				var n := Run.nearest_enemy(x2, y2, 170, done)
				if n == null: break
				Run.line(x2, y2, n.x, n.y, C("lightning"), 3, .25)
				Combat.hit_enemy(n, base * k * sd * .6, el, mods, {"no_proc": true, "form": "lance"})
				done.append(n)
		trail(el, mods, x2, y2)
		if not s.got.is_empty(): step_by(mods, s.got[-1])
		# lines left on the ground
		var lz = "flame" if el == "fire" else ("vines" if el == "plant" else ("steamwall" if el == "steam" else null))
		if lz: Run.ZN.append({"kind": lz, "x": x, "y": y, "x2": x2, "y2": y2, "w": hw + 6, "r": L, "t": 0.0, "life": 3.0 if lz == "vines" else 2.0, "cd": .2, "el": el, "dmg": base * k * sd, "mods": lingering(mods), "got": []})
		if M("lance", "Recall"):
			Run.after(.15, func():
				Run.line(x2, y2, x, y, C(el), hw * .8, .25)
				# echoes keep the element's lance damage and steel's harder blades further along the line
				var hits := _line_hits(x, y, x2, y2, hw)
				for jj in hits.size(): Combat.hit_enemy(hits[jj], base * k * sd * .7 * (1 + .2 * jj if el == "steel" else 1.0), el, mods, {"form": "lance", "no_proc": true}))
		if M("lance", "Linger"):
			Run.after(1, func():
				Run.line(x, y, x2, y2, C(el), hw * .7, .25)
				var hits := _line_hits(x, y, x2, y2, hw)
				for jj in hits.size(): Combat.hit_enemy(hits[jj], base * k * sd * .5 * (1 + .2 * jj if el == "steel" else 1.0), el, mods, {"form": "lance", "no_proc": true}))
		s.clear()  # the steps are done: let go of them
	if el == "steel":
		Run.ring(P.x, P.y, 34, "#e8e4ff", .35)
		Run.ring(P.x, P.y, 24, C("steel"), .35)
	s.step = func():
		var d0: float = s.d
		var d1 := minf(L, d0 + speed * STEP)
		var sx := x + ca * d0
		var sy := y + sa * d0
		var ex := x + ca * d1
		var ey := y + sa * d1
		if el == "earth":
			# cracks run along the ground, and the spikes burst up behind them a moment later, one after another
			Run.line(sx, sy, ex, ey, "#7a5a3a", 4, .35)
			Run.after(.3, func():
				Run.line(sx, sy, ex, ey, C("earth"), hw * 1.3, .35)
				if s.is_empty(): return
				for e in _line_hits(x, y, x2, y2, hw, d0, d1, L):
					if not s.got.has(e):
						s.got.append(e)
						s.strike.call(e))
		else:
			Run.line(sx, sy, ex, ey, C(el), hw, .3)
			for e in _line_hits(x, y, x2, y2, hw, d0, d1, L):
				if not s.got.has(e):
					s.got.append(e)
					s.strike.call(e)
		s.d = d1
		if d1 < L: Run.after(STEP, s.step)
		else: Run.after(.31 if el == "earth" else 0.0, s.finish)
	s.step.call()


static func _nova_cast(el: String, base: float, mods: Dictionary) -> void:
	var supernova := false
	if M("nova", "Supernova"):
		Run.counters.novas += 1
		supernova = Run.counters.novas % 4 == 0
	nova(el, base, mods, 2.0 if supernova else 1.0, 2.0 if supernova else 1.0)
	Kilns.gust(el, mods)
	if M("nova", "Echo"): Run.after(NovaData.KINDS[el].again, func(): nova(el, base, mods, .5))


static func _chain(el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	var P := Run.P
	var seek: bool = mods.get("runes", []).has("seeking")
	var cur := Run.nearest_enemy(tx, ty, 240 if seek else 160)
	if cur == null: cur = Run.nearest_enemy(P.x, P.y, 320)
	if cur == null: return
	var jumps := 3 + (1 if M("chain", "Arc") else 0) + (2 if M("chain", "Storm chain") else 0)
	var reach: float = 160 * (1 + mods.range) * (1.4 if M("chain", "Long arc") else 1.0) * (RuneData.SEEK_REACH if seek else 1.0)
	var stp := 1.15 if M("chain", "Overcharge") else .85
	var first := cur
	var id := web_id
	web_id += 1
	var s := {"done": [], "k": 1.0, "prev": cur, "j": 1}
	var strike := func(from: Vector2, e: Enemy, k: float):
		Run.line(from.x, from.y, e.x, e.y, C(el), 3)
		Combat.hit_enemy(e, base * k, el, mods, {"form": "chain"})
		s.done.append(e)
		if M("chain", "Web"):
			e.web = 3
			e.web_id = id
		if M("chain", "Static web"): Combat.stun_e(e, .3)
		if M("chain", "Leech"): P.mana = minf(P.max_mana, P.mana + 1)
	strike.call(P.position, cur, 1.0)
	if M("chain", "Double strike"):
		Run.after(.12, func():
			if first.hp > 0:
				Run.line(P.x, P.y, first.x, first.y, C(el), 3)
				Combat.hit_enemy(first, base, el, mods, {"form": "chain", "no_proc": true}))
	# each jump takes a moment, shorter with spell speed
	var delay: float = MagicData.TRAVEL.chainJump / (1 + mods.speed)
	var back := func():
		var prev: Enemy = s.prev
		if M("chain", "Return") and prev != first and first.hp > 0:
			Run.line(prev.x, prev.y, first.x, first.y, C(el), 3)
			Combat.hit_enemy(first, base * s.k, el, mods, {"form": "chain", "no_proc": true})
		var last: Enemy = s.prev
		if is_instance_valid(last):
			trail(el, mods, last.x, last.y)
			step_by(mods, last)
		s.clear()
	s.jump = func():
		if s.j >= jumps: return back.call()
		var prev: Enemy = s.prev
		var next := Run.nearest_enemy(prev.x, prev.y, reach, s.done)
		if next == null: return back.call()
		s.k *= stp
		strike.call(prev.position, next, s.k)
		if s.j == 1 and M("chain", "Fork"):
			var f := Run.nearest_enemy(prev.x, prev.y, reach, s.done)
			if f: strike.call(prev.position, f, s.k)
		s.prev = next
		s.j += 1
		Run.after(delay, s.jump)
	Run.after(delay, s.jump)


static func _trap(el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	var P := Run.P
	var dx := tx - P.x
	var dy := ty - P.y
	var d := Vector2(dx, dy).length()
	if d == 0: d = 1
	var max_d: float = 380 * (1 + mods.range)
	var x := P.x + dx / d * minf(d, max_d)
	var y := P.y + dy / d * minf(d, max_d)
	# Seeking: it lands by the enemy nearest where you aimed (v0.69)
	if mods.get("runes", []).has("seeking"):
		var e := Run.nearest_enemy(x, y, 200)
		if e:
			x = e.x
			y = e.y
	var trap: bool = M("trap", "Lie in wait") or M("trap", "Minefield")
	# Pair: two traps. Triad: three at 60%. Both: three at full damage.
	var n := 3 if M("trap", "Triad") else (2 if M("trap", "Pair") else 1)
	var k := .6 if M("trap", "Triad") and not Rules.merged("trap", 14) else 1.0
	var tm := mods
	if M("trap", "Imprinted"):
		tm = mods.duplicate()
		tm.statusDur += 1
	var place := func(px: float, py: float):
		var arm: float = MagicData.TRAVEL.trapArm * (.6 if M("trap", "Quick") else 1.0) / (1 + mods.speed)
		Run.TR.append({"team": "player", "x": px, "y": py, "t": 0.0 if trap else arm, "arm": arm, "age": 0.0, "trap": trap,
			"life": 60.0 if M("trap", "Minefield") else (8.0 if trap else 0.0), "el": el, "dmg": base * k, "r": 70 * (1 + mods.area) * (1.3 if M("trap", "Wide trap") else 1.0), "mods": tm})
	if n == 1: place.call(x, y)
	else:
		for j in n:
			var a := j * TAU / n
			place.call(x + cos(a) * 60, y + sin(a) * 60)
	if M("trap", "Trap storm"):
		Run.counters.traps += 1
		if Run.counters.traps % 4 == 0:
			var near := Run.E.filter(func(e): return e.hp > 0)
			near.sort_custom(func(p, q): return Vector2(p.x - P.x, p.y - P.y).length() < Vector2(q.x - P.x, q.y - P.y).length())
			for e in near.slice(0, 3): place.call(e.x, e.y)
	if M("trap", "Minefield"):
		var mine := Run.TR.filter(func(r): return r.team == "player" and r.trap)
		while mine.size() > 5: Run.TR.erase(mine.pop_front())


## A wave with every field filled (the browser's WaveE).
static func wave(o: Dictionary) -> Dictionary:
	var w := {"team": "player", "x": 0.0, "y": 0.0, "dx": 1.0, "dy": 0.0, "dist": 0.0, "max": 300.0, "w": 45.0, "el": "fire", "dmg": 0.0, "hit": [], "mods": null,
		"grow": false, "push": false, "crash": false, "near": 9e9, "back": false}
	w.merge(o, true)
	return w


static func _wave(el: String, base: float, mods: Dictionary, tx: float, ty: float) -> void:
	var P := Run.P
	var a := atan2(ty - P.y, tx - P.x)
	var fan := M("wave", "Fan")
	var k := .6 if fan and not Rules.merged("wave", 14) else 1.0
	var wm := mods.duplicate()
	wm.speed = mods.speed + (.4 if M("wave", "Swift wave") else 0.0)
	wm.statusDur = mods.statusDur + (1 if M("wave", "Erode") else 0)
	var o: Vector2 = mods.get("at", P.position)  # where you aimed, with the Distance rune (v0.69)
	var send := func():
		for da in ([-.5, 0.0, .5] if fan else [0.0]):
			Run.WV.append(wave({"x": o.x, "y": o.y, "dx": cos(a + da), "dy": sin(a + da), "max": 300 * (1 + mods.range),
				"w": 45 * (1 + mods.area) * (1.3 if M("wave", "Broad") else 1.0), "el": el, "dmg": base * k, "mods": wm,
				"grow": M("wave", "Tsunami"), "push": M("wave", "Momentum"), "crash": M("wave", "Crash")}))
	send.call()
	if M("wave", "Double"): Run.after(.3, send)


# ---------- held spells: Channel, Orbit, Beam, Aura ----------
## Called every frame while the button of slot i is held.
static func hold_slot(i: int, dt: float, tx: float, ty: float) -> void:
	var slot: Dictionary = Save.d.slots[i]
	var P := Run.P
	var ch: Dictionary = Run.chan[i]
	if slot.el == null or slot.form == null or not MagicData.HELD.has(slot.form) or P.stun > 0 or P.frozen > 0:
		ch.on = false
		return
	var el: String = slot.el
	var form: String = slot.form
	if not Rules.unlocked(el) or not Rules.unlocked(form):
		ch.on = false
		return
	Run.gem_el = el
	Run.cast_on_book(form, i)
	var mods := _mods_of_slot(i, el, form)
	mods.range += Heights.reach(Run.zone, Run.P.position, Run.P.aim) + Peaks.reach(Run.P.position, Run.P.aim)  # higher ground reaches farther (v0.68), and so does the wind behind it (v0.141)
	var drain: float = MagicData.FORM_BASE[form].mana * maxf(.2, 1 + mods.mana) * (.7 if M("channel", "Efficient") else 1.0) * dt
	if P.mana < drain:
		release(i)
		return
	P.mana -= drain
	if not ch.on:
		ch.on = true
		ch.held = 0.0
		ch.t = 0.0
		ch.reach = 0.0
		# Distance: an aura or an orbit stays where you aimed when you started it (v0.69)
		ch.at = far_point(Vector2(tx, ty), mods) if mods.runes.has("distance") and form in ["aura", "orbit"] else null
	ch.held += dt
	ch.t -= dt
	# a held spell's critical tier lasts a second at a time (v0.76): rolled when you start, again each second
	ch.crit_t = ch.get("crit_t", 0.0) - dt
	if not ch.has("tier") or ch.crit_t <= 0 or ch.held <= dt:
		ch.tier = Combat.crit_tier(Combat.crit_chance(mods, form))
		ch.crit_t = 1.0
		if ch.tier >= 2: overcrit_sound(ch.tier)
	mods.tier = ch.tier
	Run.fx_ctx = {"tier": ch.tier, "el": el}
	if Run.fight > 0 and not Run.safe():
		Rules.gain(el, .8 * dt)
		Rules.gain(form, .8 * dt)
	var base: float = MagicData.FORM_BASE[form].dmg
	var c := C(el)
	var a := atan2(ty - P.y, tx - P.x)
	if form == "beam" and mods.runes.has("seeking"): a = _seek_aim(P.position, a, 420 * (1 + mods.range))
	var ca := cos(a)
	var sa := sin(a)
	match form:
		"channel": _channel(ch, el, base, mods, c, ca, sa, dt)
		"beam": _beam(ch, el, base, mods, c, a, ca, sa, dt)
		"orbit": _orbit(ch, el, base, mods, c, dt)
		_: _aura(ch, el, base, mods, c)
	Run.fx_ctx = {}
	Sight.noise(P.position, el)


static func _channel(ch: Dictionary, el: String, base: float, mods: Dictionary, c: Color, ca: float, sa: float, dt: float) -> void:
	var P := Run.P
	# the stream reaches out from your gem first, faster with spell speed; it only hits what it has reached
	var full: float = 220 * (1 + mods.range) * (1.2 if M("channel", "Steady") else 1.0)
	ch.reach = minf(full, ch.reach + MagicData.TRAVEL.channel * (1 + mods.speed) * dt)
	var range: float = ch.reach
	var hits := Run.E.filter(func(e): return e.hp > 0 and Hits.along(e, P.x, P.y, P.x + ca * range, P.y + sa * range, 14) >= 0)
	hits.sort_custom(func(p, q): return Vector2(p.x - P.x, p.y - P.y).length() < Vector2(q.x - P.x, q.y - P.y).length())
	var t: Enemy = hits[0] if hits.size() > 0 else null
	var pen: bool = M("channel", "Penetrate") and hits.size() > 1
	# (it ends where it touches them, not in their middle)
	var ends: float = Hits.along(hits[1] if pen else t, P.x, P.y, P.x + ca * range, P.y + sa * range, 14) if t else range
	var ex: float = P.x + ca * ends
	var ey: float = P.y + sa * ends
	if t and Glassworks.is_stand_in(t):      # (a long thing, not a creature with a middle)
		var q := Glassworks.where(Vector2(ca, sa), t.position)
		ex = q.x
		ey = q.y
	Run.line(P.x, P.y, ex, ey, c, 4 + Run.rand() * 3, .06)
	if t and ch.t <= 0:
		ch.t = .15 / (1 + mods.cdr)
		var k := (1 + (minf(.5, ch.held * .1) if M("channel", "Intensify") else 0.0)) * (1.2 if M("channel", "Focus point") else 1.0)
		# Gemini: a second stream to the next enemy, each at 60% (v0.69)
		if mods.runes.has("gemini"):
			k *= RuneData.TWIN_K
			var o2 := Run.nearest_enemy(P.x, P.y, range, [t])
			if o2:
				Run.line(P.x, P.y, o2.x, o2.y, c, 3 + Run.rand() * 2, .1)
				Combat.hit_enemy(o2, base * k, el, mods, {"form": "channel", "no_proc": Run.rand() > .3})
		Combat.hit_enemy(t, base * k, el, mods, {"form": "channel", "no_proc": Run.rand() > .3, "way": Vector2(ca, sa)})
		if pen: Combat.hit_enemy(hits[1], base * k * .7, el, mods, {"form": "channel", "no_proc": true})
		if M("channel", "Siphon"): P.mana = minf(P.max_mana, P.mana + P.max_mana * .02)
		if M("channel", "Split stream"):
			var o := Run.nearest_enemy(t.x, t.y, 100, [t])
			if o and not Glassworks.is_stand_in(t):
				Run.line(t.x, t.y, o.x, o.y, c, 3, .08)
				Combat.hit_enemy(o, base * k * .5, el, mods, {"form": "channel", "no_proc": true})
		if M("channel", "Torrent") and floori(ch.held / 3) > floori((ch.held - .15) / 3):
			Run.ring(t.x, t.y, 40, c, .3)
			Combat.hit_enemy(t, base * 3, el, mods, {"form": "channel"})


static func _beam(ch: Dictionary, el: String, base: float, mods: Dictionary, c: Color, a: float, ca: float, sa: float, dt: float) -> void:
	var P := Run.P
	# the ray reaches out from your gem first, faster with spell speed; Prism splits it once it is at full length
	var full_len: float = 380 * (1 + mods.range) * (1.3 if M("beam", "Long beam") else 1.0)
	ch.reach = minf(full_len, ch.reach + MagicData.TRAVEL.beam * (1 + mods.speed) * dt)
	var len: float = ch.reach
	var hw: float = 10 * (1 + mods.area) * (3 if M("beam", "Sunbeam") else 1) * (1.5 if M("beam", "Wide beam") else 1.0)
	if M("beam", "Ignite"): mods.statusDur += 1
	if M("beam", "Lens"): mods.crit += .25
	# Twin rays: two parallel rays (60%, or full when merged with Prism); Prism splits each ray at its end.
	var offs := [-14, 14] if M("beam", "Twin rays") else [0]
	var ray_k := .6 if M("beam", "Twin rays") and not Rules.merged("beam", 14) else 1.0
	# Gemini: every ray doubled, side by side, each at 60% (v0.69)
	if mods.runes.has("gemini"):
		var two := []
		for o in offs: two.append_array([o - 12, o + 12])
		offs = two
		ray_k *= RuneData.TWIN_K
	var ends := []
	for o: int in offs:
		var sx := P.x - sa * o
		var sy := P.y + ca * o
		var x2 := sx + ca * len
		var y2 := sy + sa * len
		Run.line(sx, sy, x2, y2, c, hw * 1.6, .06)
		ends.append([sx, sy, x2, y2, ray_k])
		if M("beam", "Prism") and len >= full_len:
			for da: float in [-.45, .45]:
				var ex := x2 + cos(a + da) * 160
				var ey := y2 + sin(a + da) * 160
				Run.line(x2, y2, ex, ey, c, hw, .06)
				ends.append([x2, y2, ex, ey, ray_k * .5])
	if M("beam", "Overheat") and floori(ch.held / 2) > floori((ch.held - dt) / 2):
		for en in ends:
			Run.line(en[0], en[1], en[2], en[3], Color.WHITE, hw * 3, .3)
			for e in Run.E:
				if e.hp > 0 and Hits.along(e, en[0], en[1], en[2], en[3], hw * 2) >= 0: Combat.hit_enemy(e, base * 2, el, mods, {"form": "beam", "no_proc": true})
	if ch.t <= 0:
		ch.t = .2 / (1 + mods.cdr)
		var hit := []
		for en in ends:
			for e in Run.E:
				if e.hp > 0 and not hit.has(e) and Hits.along(e, en[0], en[1], en[2], en[3], hw) >= 0:
					hit.append(e)
					var n: int = Run.beam_hits.get(e, 0) + 1
					Run.beam_hits[e] = n
					var burn := minf(2, 1 + n * .08) if M("beam", "Burn-in") else 1.0
					Combat.hit_enemy(e, base * (1.2 if M("beam", "Focus") else 1.0) * burn * en[4], el, mods, {"form": "beam", "no_proc": Run.rand() > .3})
		for e in Run.beam_hits.keys():
			if not hit.has(e): Run.beam_hits.erase(e)


static func _orbit(ch: Dictionary, el: String, base: float, mods: Dictionary, c: Color, dt: float) -> void:
	var P := Run.P
	var n := 3 + (1 if M("orbit", "Satellite") else 0)
	var R := 62 * (1.3 if M("orbit", "Wide orbit") else 1.0)
	var big := 2.0 if M("orbit", "Planetary") else 1.0
	# runes (v0.69): Gemini doubles the orbs at 60%; Distance keeps them where you aimed; Seeking reaches out to an enemy
	var rk := 1.0
	if mods.runes.has("gemini"):
		n *= 2
		rk = RuneData.TWIN_K
	var cen: Vector2 = ch.at if ch.get("at") != null else P.position
	if mods.runes.has("seeking"):
		var e := Run.nearest_enemy(cen.x, cen.y, R * 2.2)
		if e: R = clampf(cen.distance_to(e.position), R, R * 2)
	ch.ang += dt * 3 * (1.4 if M("orbit", "Swift orbit") else 1.0) * (1 + mods.speed)
	Run.orbs = []
	var rings := [[R, 1]]
	if M("orbit", "Twin rings"): rings.append([R * .55, -1])
	if M("orbit", "Gravity"):
		for e in Run.enemies_near(cen.x, cen.y, R + 80): Combat.shove(e, (cen.x - e.x) * 20 * dt, (cen.y - e.y) * 20 * dt, dt)
	for rg in rings:
		for k in n:
			var oa: float = rg[1] * ch.ang + k * TAU / n
			var ox: float = cen.x + cos(oa) * rg[0]
			var oy: float = cen.y + sin(oa) * rg[0]
			var r: float = 8 * big * (1 + mods.area * .5)
			if M("orbit", "Shield"):
				for q in Run.PR:
					if q.team == "enemy" and Vector2(q.x - ox, q.y - oy).length() < r + q.r + 4:
						q.life = 0.0
						q.hit.append(P)
						Run.ring(q.x, q.y, 14, c, .2)
			Run.orbs.append({"x": ox, "y": oy, "r": r, "el": el, "tier": int(mods.get("tier", 0))})
			for e in Run.E:
				if e.hp <= 0 or not Hits.touch(e, ox, oy, r): continue
				var last: float = Run.orbit_hit.get(e, -9.0)
				if Run.time - last < .4: continue
				Run.orbit_hit[e] = Run.time
				Combat.hit_enemy(e, base * big * rk * (1.3 if M("orbit", "Heavy orbit") else 1.0), el, mods, {"form": "orbit"})


static func _aura(ch: Dictionary, el: String, base: float, mods: Dictionary, c: Color) -> void:
	var P := Run.P
	var R: float = 100 * (1 + mods.area) * (1.25 if M("aura", "Wider aura") else 1.0)
	var cen: Vector2 = ch.at if ch.get("at") != null else P.position  # planted where you aimed, with Distance (v0.69)
	Run.aura = {"r": R, "el": el, "at": ch.get("at"), "tier": int(mods.get("tier", 0))}
	if ch.t <= 0:
		ch.t = .5 * (.7 if M("aura", "Fast pulse") else 1.0) / (1 + mods.cdr)
		# Repel pushes out, Gravity well pulls in; with both, pulses alternate.
		Run.counters.pulses += 1
		var pulse_n: int = Run.counters.pulses
		var out: bool = M("aura", "Repel") and (not M("aura", "Gravity well") or pulse_n % 2 == 0)
		var pull: bool = M("aura", "Gravity well") and not out
		# each pulse spreads out from you, faster with spell speed
		spread(cen.x, cen.y, R, MagicData.TRAVEL.aura * (1 + mods.speed), c, .3, func(e: Enemy):
			Combat.hit_enemy(e, base * (1.25 if M("aura", "Potent") else 1.0), el, mods, {"form": "aura", "no_proc": Run.rand() > .3})
			var v := Vector2(e.x - cen.x, e.y - cen.y)
			var d := v.length() if v.length() > 0 else 1.0
			if out: Combat.shove(e, v.x / d * 180, v.y / d * 180)
			if pull: Combat.shove(e, -v.x / d * 160, -v.y / d * 160)
			if M("aura", "Mana well"): Run.P.mana = minf(Run.P.max_mana, Run.P.mana + 1))
		if M("aura", "Sanctum"): P.hp = minf(P.max, P.hp + P.max * .01)


## Letting go of a held spell. Orbit with Fling hurls its orbs outward.
static func release(i: int) -> void:
	var ch: Dictionary = Run.chan[i]
	var slot: Dictionary = Save.d.slots[i]
	if not ch.on: return
	ch.on = false
	var P := Run.P
	if slot.form == "orbit":
		if slot.el != null and M("orbit", "Fling"):
			for o in Run.orbs:
				var a := atan2(o.y - P.y, o.x - P.x)
				Run.PR.append(proj({"x": o.x, "y": o.y, "vx": cos(a) * 480, "vy": sin(a) * 480, "life": .8, "el": o.el, "form": "orbit", "dmg": MagicData.FORM_BASE.orbit.dmg * 2.0, "r": o.r,
					"mods": Rules.mods_for(slot.el, "orbit"), "pierce": 1, "child": true, "sr": 20.0}))
		Run.orbs = []
	if slot.form == "orbit" and M("orbit", "Collapse"):
		Run.ring(P.x, P.y, 220, "#b9a8ff", .3)
		for e in Run.enemies_near(P.x, P.y, 220): Combat.shove(e, (P.x - e.x) * 4, (P.y - e.y) * 4)
	if slot.form == "aura" and slot.el != null and M("aura", "Release") and Run.aura.r > 0:
		var R: float = Run.aura.r * 1.3
		var el: String = slot.el
		var m := Rules.mods_for(el, "aura")
		Run.ring(P.x, P.y, R, C(el), .5)
		for e in Run.enemies_near(P.x, P.y, R): Combat.hit_enemy(e, MagicData.FORM_BASE.aura.dmg * 3.0, el, m, {"form": "aura"})
	if slot.form == "aura": Run.aura = {"r": 0.0, "el": "fire"}
	if slot.form == "beam": Run.beam_hits.clear()


static func nova(el: String, base: float, mods: Dictionary, k: float, size := 1.0) -> void:
	var P := Run.P
	var R: float = 110 * size * (1 + mods.area) * (1.25 if M("nova", "Wide") else 1.0) * (1.4 if M("nova", "Ripple") else 1.0)
	# from you, or where you aimed with the Distance rune (v0.69)
	var o: Vector2 = mods.get("at", P.position)
	R = minf(R, Kilns.flame(o))
	Sight.noise(o, el)
	var cx := o.x
	var cy := o.y
	if M("nova", "Implode"):
		for e in Run.enemies_near(cx, cy, R * 1.4): Combat.shove(e, (cx - e.x) * 3, (cy - e.y) * 3)
	if k >= .5: trail(el, mods, cx, cy)
	var dense := 1.25 if M("nova", "Dense") else 1.0
	# each element's own, from a real cast (v0.175); the weak one of Pulse is only a ring
	if k >= .5:
		Novas.open(el, o, R, base * k * dense, mods, k, el == "water" and not mods.has("at"))
		return
	# the ring spreads out from you, faster with spell speed, hitting each creature as it reaches them
	spread(cx, cy, R, MagicData.TRAVEL.nova * (1 + mods.speed), C(el), .45, func(e: Enemy):
		var d := Vector2(e.x - cx, e.y - cy).length()
		var edge := 1.5 if M("nova", "Edge") and d > R * .65 else 1.0
		Combat.hit_enemy(e, base * k * dense * edge, el, mods, {"form": "nova", "no_proc": k < 1})
		if M("nova", "Recoil"):
			var dd := d if d > 0 else 1.0
			Combat.shove(e, (e.x - cx) / dd * 260, (e.y - cy) / dd * 260)
		if M("nova", "Shockwave"): Combat.stun_e(e, .4))


## A ring spreading out from (cx, cy) to radius R at the given speed, calling on_hit once for each creature it reaches.
static func spread(cx: float, cy: float, R: float, speed: float, c: Color, life: float, on_hit: Callable) -> void:
	var s := {"got": [], "r": 0.0}
	s.step = func():
		s.r = minf(R, s.r + speed * STEP)
		Run.ring(cx, cy, s.r, c, life if s.r >= R else .1)
		for e in Run.enemies_near(cx, cy, s.r):
			if not s.got.has(e):
				s.got.append(e)
				on_hit.call(e)
		if s.r < R: Run.after(STEP, s.step)
		else: s.clear()
	s.step.call()


# ---------- per-frame updates for spell objects ----------
static func update_shield(dt: float) -> void:
	var s := Run.shield
	var P := Run.P
	Run.sanct = maxf(0, Run.sanct - dt)
	if s.t <= 0: return
	s.t -= dt
	s.age += dt
	# Creatures touching the shield get its element's status (and its damage with Thorns).
	for e in Run.E:
		if e.hp > 0 and not s.touched.has(e) and Run.shield_covers(e.x, e.y, e.r):
			s.touched[e] = true
			if M("shield", "Thorns"): Combat.hit_enemy(e, MagicData.FORM_BASE.shield.dmg, s.el, s.mods, {"form": "shield", "no_proc": true})
			else: Combat.apply_status(e, s.el, s.dmg, s.mods, true, P.x, P.y)
	if s.t > 0: return
	# The shield drops.
	var cx: float = P.x + cos(s.ang) * s.R
	var cy: float = P.y + sin(s.ang) * s.R
	var c := C(s.el)
	if M("shield", "Shatter"):
		Run.ring(cx, cy, 80, c, .35)
		for e in Run.enemies_near(cx, cy, 80): Combat.hit_enemy(e, MagicData.FORM_BASE.shield.dmg * 1.5, s.el, s.mods, {"no_proc": true})
	if M("shield", "Aegis"): Run.WV.append(wave({"x": P.x, "y": P.y, "dx": cos(s.ang), "dy": sin(s.ang), "max": 340.0, "w": 60.0, "el": s.el, "dmg": float(MagicData.FORM_BASE.wave.dmg), "mods": s.mods}))


static func update_spells(dt: float) -> void:
	Storeys.tag()
	var P := Run.P
	step_cd = maxf(0, step_cd - dt)
	update_shield(dt)
	# Pulse: a weak nova on its own every 3 seconds, using the element of your nova slot.
	if M("nova", "Pulse"):
		Run.pulse_t += dt
		var slot = null
		for sl in Save.d.slots:
			if sl.form == "nova" and sl.el != null:
				slot = sl
				break
		if Run.pulse_t >= 3 and slot:
			Run.pulse_t = 0
			nova(slot.el, MagicData.FORM_BASE.nova.dmg, Rules.mods_for(slot.el, "nova"), .3)

	var spawned := []
	for p in Run.PR:
		if Artifacts.still(): break      # (the knot: all that is in the air stays where it is)
		Run.fx_ctx = ctx_of(p)
		if p.homing:
			var t := Run.nearest_enemy(p.x, p.y, 220, p.hit)
			if t:
				var sp := Vector2(p.vx, p.vy).length()
				var a := atan2(p.vy, p.vx)
				var d := wrapf(atan2(t.y - p.y, t.x - p.x) - a, -PI, PI)
				var na := a + clampf(d, -4 * dt, 4 * dt)
				p.vx = cos(na) * sp
				p.vy = sin(na) * sp
		p.x += p.vx * dt
		p.y += p.vy * dt
		p.gone = p.get("gone", 0.0) + Vector2(p.vx, p.vy).length() * dt
		p.life -= dt
		# Trees, boulders and walls stop magic, yours and theirs: they are cover. (Low rocks, water and lava don't.)
		if Run.zone.blocks_magic(Vector2(p.x, p.y), p.r, int(p.get("storey", -1))):
			p.life = 0.0
			if p.team == "enemy": p.hit.append(P)
			_seen(p, Vector2(p.x, p.y), 14, .2)
			# magic thrown at a trouble's walls still reaches it (a burning house is a building)
			var tr = Run.trouble.get("ent")
			if p.team == "player" and tr != null and not p.hit.has(tr) and Vector2(p.x - tr.x, p.y - tr.y).length() < tr.r + 60:
				Combat.hit_enemy(tr, p.dmg, p.el, p.mods if p.get("mods") != null else Rules.mods_for(p.el, p.form), {"form": p.form})
			continue
		if p.scatter > 0:
			p.scatter -= dt
			if p.scatter <= 0:
				p.life = 0.0
				var a := atan2(p.vy, p.vx)
				var sp := Vector2(p.vx, p.vy).length()
				for da in [-.3, 0.0, .3]:
					var q: Dictionary = p.duplicate()
					q.merge({"vx": cos(a + da) * sp, "vy": sin(a + da) * sp, "life": .8, "dmg": p.dmg * .5, "scatter": -1.0, "child": not Rules.merged("orb", 8), "hit": p.hit.duplicate()}, true)
					spawned.append(q)
				continue
		if p.team == "enemy":
			if p.wall > 0:
				if p.x < p.r or p.x > Run.zone.size.x - p.r:
					p.vx = -p.vx
					p.wall -= 1
					p.x = clampf(p.x, p.r, Run.zone.size.x - p.r)
				if p.y < p.r or p.y > Run.zone.size.y - p.r:
					p.vy = -p.vy
					p.wall -= 1
					p.y = clampf(p.y, p.r, Run.zone.size.y - p.r)
			var d := Vector2(P.x - p.x, P.y - p.y).length()
			p.near = minf(p.near, d)
			if Run.shield.t > 0 and not p.hit.has(P) and Run.shield_covers(p.x, p.y, p.r):
				# Blocked by your shield; with Reflect it flies back as yours.
				Combat.blocked(p.el, p.form, p.get("who", ""))
				Run.ring(p.x, p.y, 16, C(Run.shield.el), .2)
				if M("shield", "Reflect"):
					p.merge({"team": "player", "vx": -p.vx, "vy": -p.vy, "hit": [], "mods": Run.shield.mods, "life": 1.2, "child": true, "wall": 0}, true)
				else:
					p.life = 0.0
					p.hit.append(P)
				continue
			if (not Mates.list.is_empty() and Mates.bolt(p)) or (Artifacts.branded != null and Artifacts.brand_bolt(p)):
				p.life = 0.0
				p.hit.append(P)
				_seen(p, Vector2(p.x, p.y), 24, .2)
				continue
			if not p.hit.has(P) and Hits.you_touch(p.x, p.y, p.r, true):
				# Mid-dash it passes through you: a perfect dodge (hit_player counts it), and it can't hit you afterwards.
				if P.iframes > 0:
					p.hit.append(P)
					Combat.hit_player(p.dmg, p.el, p.form, p)
				else:
					p.life = 0.0
					p.hit.append(P)
					Combat.hit_player(p.dmg, p.el, p.form, p)
					_seen(p, Vector2(p.x, p.y), 24, .2)
			continue
		# every creature the orb touches: an orb made bigger by area can strike two close together, each with its own burst
		var ts := Run.E.filter(func(e): return e.hp > 0 and not p.hit.has(e) and Hits.touch(e, p.x, p.y, p.r))
		if ts.is_empty(): continue
		for t in ts:
			var mods: Dictionary = p.mods if p.mods != null else ZERO
			var hit := Hits.struck(t, Vector2(p.x, p.y))      # (it bursts on the part it struck)
			_seen(p, hit, maxf(p.sr, 16), .22, t)
			Combat.hit_enemy(t, p.dmg, p.el, mods, {"form": p.form, "no_proc": p.child and p.mods == null, "at": Vector2(p.x, p.y)})
			var spct: float = p.spct if p.spct != null else .35
			# the splash hurts, but only the main target gets the element's status
			if p.sr > 0 and spct > 0:
				for o in Run.enemies_near(hit.x, hit.y, p.sr):
					if not ts.has(o): Combat.hit_enemy(o, p.dmg * spct, p.el, mods, {"no_proc": true, "no_status": p.form == "orb" and p.spct != null and p.spct != 0})
			# the element's signature on a direct hit: a shove, a stun, a jump to another creature, something left on the ground
			if p.knock and t.trouble == "":
				var a := atan2(p.vy, p.vx)
				Combat.shove(t, cos(a) * p.knock, sin(a) * p.knock)
				Crash.fling(t, Crash.HARD)
			if p.stun and t.trouble == "": Combat.stun_e(t, p.stun)
			if p.cone:
				# a splash that carries on behind the target, in a cone along the orb's path
				var a := atan2(p.vy, p.vx)
				var L: float = p.cone * (1 + mods.area) * (1.6 if p.big else 1.0)
				if p.form != "orb": for da in [-.45, 0.0, .45]: Run.line(hit.x, hit.y, hit.x + cos(a + da) * L, hit.y + sin(a + da) * L, C(p.el), 3, .2)
				for o in Run.enemies_near(hit.x, hit.y, L):
					if ts.has(o) or o.trouble != "": continue
					if absf(wrapf(atan2(o.y - hit.y, o.x - hit.x) - a, -PI, PI)) < .55: Combat.hit_enemy(o, p.dmg * (p.spct if p.spct else .5), p.el, mods, {"no_proc": true, "no_status": true})
			if p.chill and t.trouble == "" and t.st.frost > 0: t.mag.frost = maxf(t.mag.frost, p.chill)
			if p.chain:
				var n := Run.nearest_enemy(t.x, t.y, 200, p.hit + ts)
				if n:
					if p.form == "orb" and p.el == "lightning":
						OrbFX.leap(hit, Vector2(n.x, n.y), int(Run.fx_ctx.get("tier", 0)))
						OrbFX.burst(p.el, Vector2(n.x, n.y), 0, .7, 0, n)
					else: Run.line(t.x, t.y, n.x, n.y, C(p.el), 3, .25)
					Combat.hit_enemy(n, p.dmg * p.chain, p.el, mods, {"no_proc": true})
			p.hit.append(t)
			if p.team == "player" and not p.child and not p.get("stepped", false):
				p.stepped = true
				step_by(p.mods, t)
		if p.zone and not p.zoned and not p.child:
			p.zoned = true
			spawn_zone(p, p.x, p.y)
		if p.splitImpact and not p.child:
			var a := atan2(p.vy, p.vx)
			var sp := Vector2(p.vx, p.vy).length()
			for da in [-.6, .6]:
				var q: Dictionary = p.duplicate()
				q.merge({"vx": cos(a + da) * sp, "vy": sin(a + da) * sp, "life": .45, "dmg": p.dmg * .4, "child": true, "splitImpact": false, "scatter": -1.0, "bounce": 0, "hit": p.hit.duplicate()}, true)
				spawned.append(q)
		if p.pierce > 0:
			p.pierce -= 1
			continue
		if p.bounce > 0:
			var n := Run.nearest_enemy(p.x, p.y, 260, p.hit)
			if n:
				p.bounce -= 1
				p.dmg *= p.fall
				var sp := Vector2(p.vx, p.vy).length()
				var a := atan2(n.y - p.y, n.x - p.x)
				p.vx = cos(a) * sp
				p.vy = sin(a) * sp
				p.life = .8
				continue
		p.life = 0.0
	Run.fx_ctx = {}
	# An orb that ends its flight without hitting anything still leaves its zone where it stopped (so you can place them).
	for p in Run.PR:
		# the Trail and Step runes act where an orb ends (v0.69)
		if p.team == "player" and p.life <= 0 and p.form == "orb" and not p.child and not p.get("ended", false):
			p.ended = true
			trail(p.el, p.mods, p.x, p.y)
			Sight.noise(Vector2(p.x, p.y), p.el)
		if p.team == "player" and p.life <= 0 and p.zone and not p.zoned and not p.child:
			p.zoned = true
			spawn_zone(p, p.x, p.y)
	update_zones(dt)
	# Creature projectiles that passed close to you without hitting were dodged.
	for p in Run.PR:
		if p.team == "enemy" and p.life <= 0 and not p.hit.has(P) and p.near < P.r + 34: Combat.dodged(p.el, p.form, false, p.get("who", ""))
	Run.PR = Run.PR.filter(func(p): return p.life > 0) + spawned

	Traps.update(dt)
	Novas.update(dt)
	for r in Run.TR:
		if r.team == "player": Storeys.acting = r.get("storey", -1)
		r.age = r.get("age", 0.0) + dt
		if r.trap:
			r.life -= dt
			var victim: bool = r.team == "player" and Traps.ready(r) and Run.E.any(func(e): return e.hp > 0 and Hits.touch(e, r.x, r.y, r.r * .6) and Storeys.reaches(Storeys.yours_now(), e))
			if victim and r.t <= 0:
				r.trap = false
				r.t = TrapData.TRODDEN
			elif r.life <= 0:
				r.trap = false
				r.t = .01
			continue
		r.t -= dt
		Run.fx_ctx = ctx_of(r)
		if r.t <= 0: erupt(r)
		Run.fx_ctx = {}
	Storeys.acting = -1
	Run.TR = Run.TR.filter(func(r): return r.trap or r.t > 0)

	var returning := []
	for w in Run.WV:
		Run.fx_ctx = ctx_of(w)
		var wm: Dictionary = w.mods if w.mods != null else ZERO
		var sp: float = 320 * (1 + wm.speed) * dt
		w.x += w.dx * sp
		w.y += w.dy * sp
		w.dist += sp
		var width: float = w.w * (1 + w.dist / 300 if w.grow else 1.0)
		var c := C(w.el)
		if w.team == "player":
			for e in Run.E:
				if e.hp <= 0 or w.hit.has(e): continue
				var rx: float = e.x - w.x
				var ry: float = e.y - w.y
				var along: float = rx * w.dx + ry * w.dy
				var across: float = absf(-rx * w.dy + ry * w.dx)
				if Hits.front(e, w.x, w.y, Vector2(w.dx, w.dy), 14, width):
					w.hit.append(e)
					Combat.hit_enemy(e, w.dmg, w.el, wm, {"form": "wave"})
				if w.push and w.hit.has(e) and absf(along) < 30: Combat.shove(e, w.dx * 60, w.dy * 60, dt)
		else:
			if not Mates.list.is_empty(): Mates.wave(w, width)
			var rx: float = P.x - w.x
			var ry: float = P.y - w.y
			var along: float = rx * w.dx + ry * w.dy
			var across: float = absf(-rx * w.dy + ry * w.dx)
			if absf(along) < 40: w.near = minf(w.near, across - width)
			if w.hit.is_empty() and Hits.you_front(w.x, w.y, Vector2(w.dx, w.dy), 14, width):
				w.hit.append(P)
				Combat.hit_player(w.dmg, w.el, "wave", w)
		if w.dist >= w.max:
			if w.team == "enemy" and w.hit.is_empty() and w.near < 40: Combat.dodged(w.el, "wave", false, w.get("who", ""))
			if w.team == "player" and not w.back:
				trail(w.el, w.mods, w.x, w.y)
				Sight.noise(Vector2(w.x, w.y), w.el)
			if w.crash and w.team == "player":
				Run.ring(w.x, w.y, 60, c)
				for e in Run.enemies_near(w.x, w.y, 60): Combat.hit_enemy(e, w.dmg * .5, w.el, wm, {"form": "wave", "no_proc": true})
			if w.team == "player" and not w.back and M("wave", "Maelstrom"): Run.SU.append({"kind": "tornado", "x": w.x, "y": w.y, "t": 3.0, "el": w.el, "dmg": w.dmg * .3, "cd": 0.0})
			# Rebound: the wave rolls back once, hitting again for 60%.
			if w.team == "player" and not w.back and M("wave", "Rebound"):
				var b: Dictionary = w.duplicate()
				b.merge({"dx": -w.dx, "dy": -w.dy, "dist": 0.0, "dmg": w.dmg * .6, "hit": [], "crash": false, "back": true}, true)
				returning.append(b)
	Run.WV = Run.WV.filter(func(w): return w.dist < w.max) + returning

	Run.fx_ctx = {}
	for s in Run.SU:
		Storeys.acting = s.get("storey", -1)
		s.t -= dt
		s.cd -= dt
		if s.kind == "tornado":
			if s.cd <= 0:
				s.cd = .4
				for e in Run.enemies_near(s.x, s.y, 55):
					Combat.hit_enemy(e, s.dmg, s.el, ZERO, {"no_proc": true})
					Combat.shove(e, (s.x - e.x) * 2, (s.y - e.y) * 2, .4)
		elif s.cd <= 0:
			var t := Run.nearest_enemy(s.x, s.y, 230)
			if t:
				s.cd = 1.0
				Run.line(s.x, s.y, t.x, t.y, C("plant"), 3)
				Combat.hit_enemy(t, s.dmg, "plant", ZERO, {"no_proc": true})
	Storeys.acting = -1
	Run.SU = Run.SU.filter(func(s): return s.t > 0)


static func erupt(r: Dictionary) -> void:
	if r.get("look", "") != "maw": Traps.spring(r)
	if r.team == "player":
		Sight.noise(Vector2(r.x, r.y), r.el)
		var got := Run.enemies_near(r.x, r.y, r.r)
		if r.dmg > 0: trail(r.el, r.mods, r.x, r.y)
		if not got.is_empty(): step_by(r.mods, got[0])
		if M("trap", "Afterburst") and r.dmg > 0:
			# (once it has done what it does: Traps)
			Run.after(TrapData.KINDS[r.el].again, func(): Traps.spring(r, .5))
		if M("trap", "Chain reaction"):
			for o in Run.TR:
				if not is_same(o, r) and o.team == "player" and Vector2(o.x - r.x, o.y - r.y).length() < 140:
					o.trap = false
					o.t = minf(o.t if o.t > 0 else .12, .12)
	else:
		if not Mates.list.is_empty(): Mates.burst(r)
		var d := Vector2(Run.P.x - r.x, Run.P.y - r.y).length()
		if Hits.you_touch(r.x, r.y, r.r):
			var hp: float = Run.P.hp
			Combat.hit_player(r.dmg, r.el, "trap", r)
			r.got = Run.P.hp < hp      # (the lurker's mouth shuts over you, unless you got away or stopped it)
		elif d < r.r + 50: Combat.dodged(r.el, "trap", false, r.get("who", ""))

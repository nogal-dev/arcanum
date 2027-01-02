class_name Creatures
## Creatures in a zone (enemies.ts in the browser): packs, behaviour, their magic, and telegraphed attacks.
## Every attack warns before it lands, so it can be dodged. Line by line with enemies.ts, so parity can compare.

static func M(id: String, n: String) -> bool: return Rules.mile(id, n)
static func C(el: String) -> Color: return Color(MagicData.ELEMENTS[el].c) if el != "" else Combat.PLAIN


## Fill the zone with its packs and boss (populate). Positions are fixed per zone (seeded), as in the browser.
static func populate(world: GameWorld, zone_id: String) -> void:
	if Storm.taken(zone_id) or Spill.taken(zone_id) or Favour.taken(zone_id) or Surge.taken(zone_id) or Beacon.taken(zone_id) or ReedNight.taken(zone_id): return      # (that night there is only who the quest puts there)
	var z: Dictionary = WorldData.ZONES[zone_id]
	var lv := Rules.zone_levels(zone_id)
	var lo: int = lv[0]
	var hi: int = lv[1]
	var seed := [1]
	var rnd := func() -> float:
		seed[0] = (seed[0] * 9301 + 49297) % 233280
		return seed[0] / 233280.0
	var spawns: Array = z.get("spawns", [])
	# (one by itself, "lone", is as strong as the zone gets, never an elite, and the packs don't count it)
	var packs := maxi(1, spawns.filter(func(q): return not q.has("lone")).size() - 1)
	var camp := Bandits.camp_pack(zone_id) if zone_id != OpenDoor.ZONE or not OpenDoor.night() else -1
	for i in spawns.size():
		var sp: Dictionary = spawns[i]
		if Deaf.empties(zone_id, Vector2(sp.x, sp.y)): continue
		# a pack that is an outlaw camp (v0.65)
		if i == camp:
			Bandits.populate(world, zone_id, Vector2(sp.x, sp.y), mini(hi, lo + floori((hi - lo) * float(i) / packs) + 1))
			continue
		for k in Porter.pack(zone_id, Quarry.pack(zone_id, i, int(sp.n))):
			var a: float = rnd.call() * PI * 2
			var r: float = 20 + rnd.call() * 70
			var lvl: int = lo + floori((hi - lo) * minf(1, float(i) / packs) + rnd.call() * 1.5)
			var elite := k == 0 and i % 3 == 2 and not sp.has("lone")
			var types: Array = sp.types
			var at := Vector2(sp.x + cos(a) * r, sp.y + sin(a) * r)
			# never inside a house: round the pack's middle to a clear side
			for turn in 7:
				if not Settle.in_house(zone_id, at): break
				at = Vector2(sp.x, sp.y) + (at - Vector2(sp.x, sp.y)).rotated(PI / 4)
			var kind: String = types[k % types.size()]
			if WaterFoes.on and WaterFoeData.FEET.has(kind): at = WaterFoes.place(kind, at)
			world.add_creature(Enemy.make(kind, at, mini(hi, lvl), "elite" if elite else "normal"))
	Guild.populate(world, zone_id)
	# A guardian you defeated stays down until you next load the game, so you can come back out of its dungeon in peace.
	var boss = z.get("boss")
	if boss and not (z.has("map") and Run.boss_down.get(boss.type, false)) and not Porter.gone(boss.type) and not Nest.gone(boss.type) and not OpenDoor.empty_pit(zone_id) and not (boss.type == WitchData.WHO and Witch.gone(zone_id)) and Colossus.wanted(zone_id) == 0 or boss and Colossus.wanted(zone_id) > 0:
		world.add_creature(Enemy.make(boss.type, Vector2(boss.x, boss.y), hi + 1, "boss"))


## One attack of a creature, toward you or whoever it goes for (attack).
static func attack(e: Enemy, a: Dictionary, P: Body = Run.P) -> void:
	var dmg: float = e.dmg * (.75 if e.st.steam > 0 else 1.0)
	if e.st.steam > 0 and M("steam", "Blind") and Run.rand() < 1.0 / 3:
		Run.txt(e.x, e.y - e.r - 10, "Fizzle", C("steam"))
		return
	var ang := atan2(P.y - e.y, P.x - e.x)
	var ca := cos(ang)
	var sa := sin(ang)
	var range_: float = a.range
	var said := Run.TE.size()
	e.cast_at = Run.time
	e.cast_ang = ang
	e.cast_len = 0.0
	Dress.strikes(e)
	if ForgeFoes.is_it(e) and ForgeFoes.attack(e, a, dmg, ang, P): return
	if WaterFoes.is_it(e): return WaterFoes.attack(e, a, dmg, ang, P)
	match a.form:
		"strike":
			# a blow in front of them, short and quick to warn
			var len: float = range_ + 10
			Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": e.x + ca * len, "y2": e.y + sa * len, "r": 0.0, "w": a.get("w", BanditData.STRIKE_W), "t": BanditData.STRIKE_T, "total": BanditData.STRIKE_T, "el": "", "form": "strike", "dmg": dmg})
		"shot":
			# an arrow: the archer draws along a line, then looses
			var len: float = range_ + 60
			Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": e.x + ca * len, "y2": e.y + sa * len, "r": 0.0, "w": BanditData.SHOT_W, "t": BanditData.SHOT_T, "total": BanditData.SHOT_T, "el": "", "form": "shot", "dmg": dmg})
		"stab":
			# the assassin lunges in, then strikes where you were
			e.hidden_t = -1.0
			e.kx += ca * BanditData.STAB_PUSH
			e.ky += sa * BanditData.STAB_PUSH
			Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": P.x + ca * 30, "y2": P.y + sa * 30, "r": 0.0, "w": BanditData.STRIKE_W, "t": BanditData.STAB_T, "total": BanditData.STAB_T, "el": "", "form": "stab", "dmg": dmg * 1.3})
		"orb":
			# Enemy magic follows the same element speeds as yours.
			var sp: float = (330.0 if e.def.id == "hawk" or e.def.id == "wisp" else 260.0) * (1 + MagicData.EL_SPEED[a.el])
			Run.PR.append(Spells.proj({"team": "enemy", "x": e.x, "y": e.y, "vx": ca * sp, "vy": sa * sp, "life": (range_ + 80) / sp, "el": a.el,
				"form": "orb", "dmg": dmg, "r": 7.0, "child": true}))
			if e.def.id == "pebble":
				# (its own fist, from the end of its arm: v0.158)
				var from := StoneArt.fist_from(e, ang)
				var to := (P.position - from).normalized() if P.position.distance_to(from) > 24 else Vector2(ca, sa)
				Run.PR[-1].merge({"x": from.x, "y": from.y, "vx": to.x * sp, "vy": to.y * sp, "look": "fist", "dress": e.dress}, true)
			elif e.def.id == "wisp":
				# (the light out of its lantern: v0.161)
				var from := MarshArt.light_from(e, ang)
				var to := (P.position - from).normalized() if P.position.distance_to(from) > 24 else Vector2(ca, sa)
				Run.PR[-1].merge({"x": from.x, "y": from.y, "vx": to.x * sp, "vy": to.y * sp, "look": "light"}, true)
			elif ForgeFoes.is_it(e): ForgeFoes.spat(e, Run.PR[-1], ang, P, sp)
			elif Hunts.is_it(e): Hunts.spat(e, Run.PR[-1], ang, P, sp)
		"lance":
			var len := range_ + 40
			Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": e.x + ca * len, "y2": e.y + sa * len, "r": 0.0, "w": 16.0, "t": .75, "total": .75, "el": a.el, "form": "lance", "dmg": dmg * 1.4})
		"nova":
			Run.TE.append({"kind": "ring", "x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": range_, "w": 0.0, "t": .8, "total": .8, "el": a.el, "form": "nova", "dmg": dmg * 1.3})
		"chain":
			if e.tier == "boss":
				# The Gale Sovereign: a bolt that ricochets off the walls, while it lunges across the room itself.
				Run.PR.append(Spells.proj({"team": "enemy", "x": e.x, "y": e.y, "vx": ca * 380, "vy": sa * 380, "life": 4.0, "el": a.el, "form": "chain",
					"dmg": dmg * 1.2, "r": 10.0, "child": true, "wall": 4}))
				e.kx += ca * 700
				e.ky += sa * 700
			else:
				Run.TE.append({"kind": "chain", "x": e.x, "y": e.y, "x2": P.x, "y2": P.y, "r": range_ + 30, "w": 0.0, "t": .6, "total": .6, "el": a.el, "form": "chain", "dmg": dmg})
		"orbit":
			# The Forgemother: rings of fire circle her for a while.
			for k in 6:
				Run.EO.append({"owner": e, "ang": k * PI / 3, "R": 70.0 + (k % 2) * 60, "t": 6.0, "el": a.el, "dmg": dmg * .8, "x": e.x, "y": e.y, "hitAt": -9.0, "near": 9e9})
		"trap":
			Run.TR.append({"team": "enemy", "x": P.x, "y": P.y, "t": 1.1 if e.def.id == "lurker" else MagicData.TRAVEL.trapArm, "arm": MagicData.TRAVEL.trapArm, "age": 0.0, "trap": false, "life": 0.0, "el": a.el, "dmg": dmg * 1.6, "r": 62.0, "mods": null})
			if e.def.id == "lurker": MarshArt.open(Run.TR[-1])
		"beam":
			# A long ray that warns, then burns along its line.
			var len := range_ + 80
			Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": e.x + ca * len, "y2": e.y + sa * len, "r": 0.0, "w": 12.0, "t": .9, "total": .9, "el": a.el, "form": "beam", "dmg": dmg * 1.6})
		"aura":
			Run.TE.append({"kind": "ring", "x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": range_, "w": 0.0, "t": 1.0, "total": 1.0, "el": a.el, "form": "aura", "dmg": dmg * 1.5})
		"wave":
			Run.WV.append(Spells.wave({"team": "enemy", "x": e.x, "y": e.y, "dx": ca, "dy": sa, "max": range_ + 60, "w": 50.0, "el": a.el, "dmg": dmg * 1.2}))
	if Run.TE.size() > said: e.cast_len = Run.TE[-1].total
	if e.def.id == "archer" and Run.TE.size() > said: MarshArt.nock(e, Run.TE[-1], P)


## Telegraphs whose time is up land (resolveTele).
static func resolve_tele() -> void:
	var P := Run.P
	for t in Run.TE:
		if t.t > 0: continue
		Natures.out(t)
		var c := C(t.el)
		if t.has("colossus"):
			Colossus.land(t)
			continue
		if not Run.SHIELDS.is_empty() and not t.get("hazard", false) and Shields.halts(t): continue      # (your shield, right in front of whoever did it)
		if not Mates.list.is_empty(): Mates.land(t)
		if Artifacts.branded != null: Artifacts.brand_land(t)
		if t.has("stray") and t.kind == "line": OrbWays.own_line(t)
		if t.kind == "line":
			var hit := Hits.you_along(t.x, t.y, t.x2, t.y2, t.w) >= 0
			if not t.has("arrow") and not t.has("body"): Run.FX.append({"type": "line", "x": t.x, "y": t.y, "x2": t.x2, "y2": t.y2, "r": 0.0, "c": c, "w": t.w, "life": .25, "t": .25})
			# A line attack coming from in front of your raised shield is blocked.
			if hit and Run.shield_faces(t.x, t.y):
				Combat.blocked(t.el, t.form, t.get("who", ""), t)
				if t.has("arrow"): MarshArt.snap(t)
			elif hit and Hired.covers(t): Combat.dodged(t.el, t.form, false, t.get("who", ""))
			elif hit: Combat.hit_player(t.dmg, t.el, t.form, t)
			elif Run.on_segment(P.x, P.y, t.x, t.y, t.x2, t.y2, t.w + P.r + 45) >= 0: Combat.dodged(t.el, t.form, false, t.get("who", ""))
		elif t.kind == "ring":
			if not t.has("body"): Run.ring(t.x, t.y, t.r, c, .4)
			var d := Vector2(P.x - t.x, P.y - t.y).length()
			var form = null if t.get("hazard", false) else t.form
			if Hits.you_touch(t.x, t.y, t.r):
				var was := P.hp
				Combat.hit_player(t.dmg, t.el, form, t)
				if t.has("push") and P.hp < was: throw_you(t, t.push)
			elif d < t.r + 50: Combat.dodged(t.el, form, false, t.get("who", ""))
			# Falling rocks do not care whose side you are on.
			if t.get("hazard", false):
				for e in Run.E:
					if Hits.touch(e, t.x, t.y, t.r): Combat.deal(e, t.dmg * 1.5, c, true)
		elif t.has("took"): Run.FX.append({"type": "line", "x": t.x, "y": t.y, "x2": t.took.x, "y2": t.took.y, "r": 0.0, "c": c, "w": 6.0, "life": .25, "t": .25})
		else:
			# A chain locks on where you were; step out of its reach to dodge.
			var d := Vector2(P.x - t.x, P.y - t.y).length()
			if d < t.r and Run.shield_faces(t.x, t.y): Combat.blocked(t.el, t.form, t.get("who", ""), t)
			elif d < t.r:
				Run.FX.append({"type": "line", "x": t.x, "y": t.y, "x2": P.x, "y2": P.y, "r": 0.0, "c": c, "w": 3.0, "life": .25, "t": .25})
				Combat.hit_player(t.dmg, t.el, t.form, t)
			else: Combat.dodged(t.el, t.form, false, t.get("who", ""))
	Run.TE = Run.TE.filter(func(t): return t.t > 0)


## You go that far, whatever it is that throws you.
static func throw_you(t: Dictionary, far: float) -> void:
	var way := Run.P.position - Vector2(t.x, t.y)
	var u := way.normalized() if way.length() > 2 else -Vector2.from_angle(Run.P.velocity.angle())
	Run.P.kx += u.x * far * 7      # (a push dies away at seven a second: Player)
	Run.P.ky += u.y * far * 7


## The Forgemother's circling orbs (updateOrbs).
static func update_orbs(dt: float) -> void:
	var P := Run.P
	for o in Run.EO:
		o.t -= dt
		o.ang += dt * (-1.6 if o.R > 100 else 2.2)
		o.x = o.owner.x + cos(o.ang) * o.R
		o.y = o.owner.y + sin(o.ang) * o.R
		var d := Vector2(P.x - o.x, P.y - o.y).length()
		o.near = minf(o.near, d)
		if Hits.you_touch(o.x, o.y, 11) and Run.time - o.hitAt > .8:
			o.hitAt = Run.time
			Combat.hit_player(o.dmg, o.el, "orbit", o)
	# An orb that came close and never hit you counts as a dodge when it fades.
	for o in Run.EO:
		if (o.t <= 0 or o.owner.hp <= 0) and o.hitAt < 0 and o.near < P.r + 40: Combat.dodged(o.el, "orbit", false, o.get("who", ""))
	Run.EO = Run.EO.filter(func(o): return o.t > 0 and o.owner.hp > 0)


## Creatures walk around trees, rocks and lava: if the way ahead is blocked they try turning 35, 70 and 105 degrees,
## keeping to the side that worked last time so they don't dither. In lava already (pushed in), they just head out.
static func steer(e: Body, mv: Vector2, zone: Zone) -> Vector2:
	var swims := e is Enemy and Tide.swims(e)
	if zone.in_lava(e.position) or not e.stair.is_empty() or (not swims and Tide.deep(zone, e.position)): return mv
	var L := e.r + 26
	var side := e.steer if e.steer != 0 else 1
	# (it was getting nowhere, one side and the other: now only round by this one, as far back as it takes)
	if e is Enemy and e.round_t > 0:
		for a: float in [0.0, .6, 1.2, 1.8, 2.4, 3.0]:
			var n := mv.rotated(a * side)
			if not zone.bad_step(e.position + n * (e.r + 8), e.r, e.storey, swims) and Heights.step(zone, e.position, e.position + n * (e.r + 8)) == 0: return n
	for a: float in [0.0, .6, -.6, 1.2, -1.2, 1.8, -1.8]:
		var n := mv.rotated(a * side)
		if not zone.bad_step(e.position + n * L, e.r, e.storey, swims) and Heights.step(zone, e.position, e.position + n * L) == 0 \
				and ((e is Enemy and Spire.flyer(e)) or Spire.ground(zone, e.position + n * L)):
			if a < 0: e.steer = -side
			return n
	# (nothing free that far ahead, as close behind a tent: a short step, along whatever it is)
	for a: float in [0.0, .6, -.6, 1.2, -1.2, 1.8, -1.8, 2.4, -2.4]:
		var n := mv.rotated(a * side)
		if not zone.bad_step(e.position + n * 9, e.r - 1, e.storey, swims) and Heights.step(zone, e.position, e.position + n * (e.r + 6)) == 0 \
				and ((e is Enemy and Spire.flyer(e)) or Spire.ground(zone, e.position + n * (e.r + 6))):
			if a < 0: e.steer = -side
			return n
	return Vector2.ZERO


## Caught on the corner of something by the way: the squares it goes by join along their middles, or a little to one side
## (tools/carto/reach.py), so onto the one of those lines that is free, and along it.
static func unstick(e: Body, mv: Vector2, zone: Zone) -> Vector2:
	if not Heights.has(zone): return Vector2.ZERO
	var swims := e is Enemy and Tide.swims(e)
	var on := Vector2(signf(mv.x), 0) if absf(mv.x) > absf(mv.y) else Vector2(0, signf(mv.y))
	var side := on.orthogonal()
	var c := (Vector2(Heights._cell(zone, e.position)) + Vector2(.5, .5)) * Heights.TILE
	for s: float in [0.0, 8.0, -8.0]:
		var a := c + side * s
		if zone.bad_step(a, e.r - 1, e.storey, swims) or zone.bad_step(a + on * 24, e.r - 1, e.storey, swims) or zone.bad_step(a + on * 48, e.r - 1, e.storey, swims): continue
		var off := (a - e.position).dot(side)
		if absf(off) < 3: return on
		return side * signf(off) if (e.position - a).dot(on) > -4 else e.position.direction_to(a)
	return mv


## Is it getting anywhere? Caught in a corner (between two tents), it takes one side and keeps to it for a while.
## (Not for whoever is held, or moves some other way, like the Archivist stranded.)
static func _going(e: Enemy, mv: Vector2, dt: float) -> void:
	e.round_t = e.round_t - dt if mv != Vector2.ZERO else 0.0
	if not e.aggro or mv == Vector2.ZERO or e.st.frost > 0 or e.stun > 0 or e.frozen > 0 or e.position.distance_to(e.got) > 26:
		e.got = e.position
		e.still = 0.0
		return
	e.still += dt
	if e.still < .9: return
	e.still = 0.0
	e.steer = -e.steer if e.steer != 0 else -1
	e.round_t = 1.6


## Beyond this from you, creatures sleep.
const SLEEP := 1500.0

## One frame of every creature (updateEnemies): orbs, telegraphs, then each creature's mind and movement.
## Deaths are handled by the world, which also hides and frees the node.
static func update(dt: float, zone: Zone) -> void:
	var P := Run.P
	update_orbs(dt)
	# (inside a circle of your sand time goes slowly for them: what they are about to do, too)
	var sandy := Run.ORBITS.any(func(w): return w.el == "sand" and w.ended < 0)
	for t in Run.TE: t.t -= dt * (Orbits.clock(t.by.position, t.by) if sandy and t.get("by") is Enemy and is_instance_valid(t.by) else 1.0)
	resolve_tele()
	Run.fight = maxf(0, Run.fight - dt)
	for e: Enemy in Run.E:
		if e.trouble != "": continue
		# A creature that has noticed you keeps the fight on; casting teaches only in a fight.
		if e.aggro and e.hp > 0: Run.fight = Run.FIGHT_TAIL
		var whole := e.hp
		Combat.tick_status(e, dt, true)
		if WaterFoes.shut(e): e.hp = whole      # (nothing gets in, nor goes on hurting it there)
		# (you, or whoever fights beside you)
		var Q: Body = P if Mates.list.is_empty() and e.after == null else Mates.prey(e)
		if not Run.SHADES.is_empty() and e.after == null: Q = Umbra.bait(e, Q)
		if not Shields.decoy.is_empty() and e.after == null: Q = Shields.bait(e, Q)
		if e.has_meta("mirage"): Q = Chains.bait(e, Q)
		if not Run.AURAS.is_empty() and e.after == null: Q = Auras.bait(e, Q)
		if not Run.ARMS.is_empty() and e.after == null: Q = Armours.bait(e, Q)
		if not Run.WAVES.is_empty(): Q = Waves.bait(e, Q)
		var dv := Vector2(Q.x - e.x, Q.y - e.y)
		var d := dv.length()
		if d == 0: d = 1
		# far from you, with nothing on its mind, it does nothing and is not drawn again (v0.115: a big zone has eighty)
		# (but not in a quest's night: they are few, and all of it goes on at once)
		var far := not Sight.night and P.position.distance_squared_to(e.position) > SLEEP * SLEEP and not e.aggro and e.yielded == "" and absf(e.kx) + absf(e.ky) < 1 and e.stair.is_empty()
		if far == e.is_processing(): e.set_process(not far)
		if far: continue
		# in sight: its page in the bestiary opens (an assassin, once it shows itself)
		if d < BestiaryData.SIGHT and not Save.d.beasts.has(e.def.id) and Bestiary.has(e.def.id) and not NightFoes.unseen(e) and not e.sunk and not (e.def.get("hidden", false) and e.hidden_t >= 0):
			Bestiary.met(e.def.id, e.position)
			Dress.seen(e)
		if ForgeFoes.still(e) and (e.has_meta("dazed") or e.has_meta("aloft")): ForgeFoes.drop(e)
		var watery := WaterFoes.is_it(e)
		if e.def.id == "frostworm": RimeFoes.clings(e)
		if watery and (e.has_meta("dazed") or e.has_meta("aloft")): WaterFoes.drop(e)
		if (NightFoes.is_it(e) or Sickles.is_it(e)) and (e.has_meta("dazed") or e.has_meta("aloft") or e.has_meta("borne") or e.has_meta("whirl") or e.has_meta("spun")): NightFoes.drop(e)
		# (the hand bell, v0.128: it has lost you)
		if e.has_meta("dazed") and Artifacts.dazed(e, dt, zone): continue
		if not Beams.on.is_empty() and Beams.dozes(e, dt, zone): continue
		if e.has_meta("borne") and Lances.borne(e, dt, zone): continue
		if e.has_meta("hooked") and Channels.hooked(e, dt, zone): continue
		if e.has_meta("masked") and Rings.masked(e, dt, zone): continue
		if e.has_meta("spun") and Shields.spun(e, dt, zone): continue
		if e.has_meta("moth") and Traps.moth(e, dt, zone): continue
		if e.has_meta("scared") and not e.has_meta("aloft") and Waves.scared(e, dt, zone): continue
		if e.has_meta("aloft") and Artifacts.aloft(e, dt, zone): continue
		if e.has_meta("whirl") and Novas.whirled(e, dt, zone): continue
		# people think for themselves first (yielding, hiding, friendly outlaws)
		if e.def.has("person") and Bandits.update(e, dt, d, zone): continue
		# a light draws the sips away from you (v0.96)
		if Lamps.is_sip(e) and Lamps.mind(e, dt, zone): continue
		# the white ones in the fog of the marsh go to any light (v0.123)
		if Sinking.mind(e, dt, zone): continue
		# the quarry's Colossus, a heap of stones until something wakes it (v0.119)
		if Colossus.mind(e, dt, zone): continue
		# the one on the ice, who turns her back on you (v0.126)
		if Witch.mind(e, dt, zone): continue
		# the Forge's Guardian, that doesn't leave its door (v0.138)
		if Porter.mind(e, dt, zone): continue
		# the one who holds the chain, up in the nest (v0.145)
		if Nest.mind(e, dt, zone): continue
		# those of the mud before the lighthouse, that go to any light of yours (v0.127)
		if Beacon.drawn(e, dt, zone): continue
		# what the adventurers are after (v0.170)
		if Hunts.mind(e, dt, zone): continue
		# those who are after a cart (v0.174)
		if Escort.mind(e, dt, zone): continue
		# what is to be taken alive, while it can't or won't (v0.178)
		if Cage.mind(e, dt, zone): continue
		# those of the night (v0.180)
		if NightFoes.mind(e, dt, zone, Q): continue
		var apart := not Storeys.together(e, Q)      # (on another floor of a house)
		if not e.aggro and not e.asleep and e.wits.is_empty() and not apart and d < (460 if e.tier == "boss" else 360 if e.march.is_empty() else Mates.IN_THE_WAY) * (ArtifactData.DARK_NEAR if Artifacts.dark() else 1.0) * Peaks.notices(e.position) and Q.hp > 0 \
				and absf(Heights.level(zone, e.position) - Heights.level(zone, Q.position)) < PeaksData.TOO_HIGH:
			e.aggro = true
			for o: Enemy in Run.E:
				# (a camp has its own alarm: world/bandits.gd)
				if o.trouble == "" and o.yielded == "" and o.camp == "" and Vector2(o.x - e.x, o.y - e.y).length() < 180: o.aggro = true
		if e.aggro and d > 1300 and not Sight.night: e.aggro = false
		var pace := Orbits.clock(e.position, e) if sandy else 1.0
		var f := Combat.speed_factor(e, true) * pace
		var mv := Vector2.ZERO
		var round_ := false      # (they go by the way round)
		if e.aggro and Q.hp > 0:
			var atks: Array = e.def.attacks
			if e.def.id == "forgegolem" and ForgeFoes.is_it(e) and not ForgeFoes.still(e): e.atk_idx = ForgeGolem.which(e, d)
			if watery: e.atk_idx = WaterFoes.which(e, d)
			var a: Dictionary = atks[e.atk_idx % atks.size()]
			var reach: float = a.range * (1 + Heights.reach(zone, e.position, Q.position))
			var want: float = a.get("keep", minf(reach * .6, 220))
			if apart or not e.stair.is_empty(): mv = Storeys.way(e, Q)      # (up or down to your floor, and off the stair before anything else)
			elif d > want:
				mv = dv / d
				# on another level, or with a cliff between: the way round, by the ramps (v0.68); and in a quest's night, from far off
				if Heights.has(zone) and ((Sight.night and d > 420) or absf(Heights.level(zone, e.position) - Heights.level(zone, Q.position)) >= .5 or Heights.step(zone, e.position, e.position + mv * (e.r + 30)) != 0):
					var way := Heights.toward_player(zone, e.position)
					if way != Vector2.ZERO:
						mv = way
						round_ = true
			elif d < want * .5: mv = -dv / d * .5
			e.cd -= dt * pace * (1.0 if f > 0 or (e.clutched > Run.time and e.stun <= 0 and e.frozen <= 0) else 0.0) * (.75 if e.st.frost > 0 and M("frost", "Numb") else 1.0)
			# (the pebble sprite has to whirl its arm first: it waits until you are within reach)
			if d >= reach + 20 and StoneArt.lead(e) > 0: e.cd = maxf(e.cd, StoneArt.lead(e))
			if watery and not WaterFoes.ready(e): e.cd = maxf(e.cd, .1)
			var clear := OrbWays.out_of(e, reach)
			if clear != Vector2.ZERO:
				mv = clear
				e.cd = maxf(e.cd, .1)
			if e.cd <= 0 and not apart and d < reach + 20 and e.stun <= 0 and e.frozen <= 0:
				var lists := [Run.TE, Run.PR, Run.WV, Run.TR, Run.EO]
				var had := lists.map(func(l): return l.size())
				attack(e, a, Q)
				Shields.fooled(Q, e.position)
				if Q != P and not Run.ARMS.is_empty(): Armours.fooled(e, Q, Run.TE[-1].t if Run.TE.size() > had[0] else .35, Run.PR.size() != had[1])
				if Q != P and not Run.AURAS.is_empty() and Run.PR.size() == had[1]: Auras.fooled(e, Q, Run.TE[-1].t if Run.TE.size() > had[0] else .35)
				# what they cast remembers who cast it (the bestiary) and, for its bolts and marks, how high they stood
				# (higher ground hits harder, v0.68)
				var lv := Storeys.height(e)
				for i in lists.size():
					for k in range(had[i], lists[i].size()):
						lists[i][k].who = e.def.id
						lists[i][k].by = e
						if Storeys.on(): lists[i][k].storey = e.storey
						if i < 2: lists[i][k].lv = lv
						Natures.shorten(e, lists[i][k])
				if e.has_meta("mirage"): Chains.misled(e, lists, had)
				OrbWays.astray(e, lists, had)
				if Run.PR.size() > had[1] or Run.WV.size() > had[2] or Run.EO.size() > had[4]: e.owes = false
				e.nat.shrink = -9.0
				e.cd = a.cd * (.8 if e.tier == "boss" else .9) * (.85 + Run.rand() * .3)
				e.atk_idx += 1
				if ForgeFoes.is_it(e): ForgeFoes.rest(e)
				if watery: WaterFoes.rest(e)
		elif not e.march.is_empty(): mv = Mates.marching(e)
		else:
			# Drift back home when not fighting.
			var h := Vector2(e.hx - e.x, e.hy - e.y)
			if h.length() > 20: mv = h / h.length() * .5
		if mv != Vector2.ZERO and not (apart and e.aggro and Storeys.close):
			var to := steer(e, mv, zone)
			mv = unstick(e, mv, zone) if to == Vector2.ZERO and round_ else to
		if MarshArt.still(e) or ForgeFoes.still(e) or (watery and WaterFoes.still(e)): mv = Vector2.ZERO
		_going(e, mv * e.sp * f, dt)
		var go: Vector2 = mv * e.sp * f * Natures.pace(e) * Archive.pace(zone, e)
		e.move(dt, WaterFoes.walk(e, go, dt) if watery else go, zone)
		if watery: WaterFoes.step(e, dt)
		if ForgeFoes.is_it(e): ForgeFoes.step(e, dt)

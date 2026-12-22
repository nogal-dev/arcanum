class_name Forge
extends Node2D
## The Ember Forge of our own (v0.77; the floors, numbers and texts are in ForgeData). The static part is the floor's
## working: the pour running down its channels, sluices, moulds and plugs with their heat, trip hammers, the lift and
## the waystone. This node draws the floor; Over draws what stands above people, and Dark the darkness, which the
## molten metal lights. Moulds, plugs and the furnace are stand-ins in Run.E, so fire of every form heats them;
## Combat.hit_enemy hands their hits to hit().

## What lives while you are on a floor.
static var w := {}
## Set when you arrive by the lift, so it doesn't carry you on until you have stepped off.
static var riding := false


static func T(s: String) -> String: return TranslationServer.translate(s)
static func num(zone: Zone) -> int: return int(zone.def.get("forge", 0)) if zone != null else 0
static func on(zone: Zone) -> bool: return num(zone) > 0
static func F(n: int) -> Dictionary: return ForgeData.FLOORS.get(n, {})
static func at(v) -> Vector2: return Vector2(v[0], v[1]) * ForgeData.T
static func box(r) -> Rect2: return Rect2(r[0] * ForgeData.T, r[1] * ForgeData.T, r[2] * ForgeData.T, r[3] * ForgeData.T)


## The Forge's part of the save: moulds cast, plugs melted ("floor:i"), the sluices' turns, waystones.
static func _d() -> Dictionary:
	if not Save.d.get("forge") is Dictionary: Save.d.forge = {}
	var s: Dictionary = Save.d.forge
	for k in ["cast", "plugs", "woken", "mended", "fed", "keys", "locks"]:
		if not s.has(k): s[k] = []
	for k in ["gates", "way", "tries"]:
		if not s.has(k): s[k] = {}
	return s


## (a mould of the lock's is done while its piece is in the door)
static func cast_done(n: int, i: int) -> bool:
	return _d().cast.has("%d:%d" % [n, i]) or _d().keys.has("%d:%d" % [n, i])
static func plug_gone(n: int, i: int) -> bool: return _d().plugs.has("%d:%d" % [n, i])
static func mended(n: int, i: int) -> bool: return _d().mended.has("%d:%d" % [n, i])
static func fed(n: int, i: int) -> bool: return _d().fed.has("%d:%d" % [n, i])
static func gate_out(n: int, i: int) -> int:
	return int(_d().gates.get("%d:%d" % [n, i], 0)) % F(n).gates[i].outs.size()


## Is what mould i makes there? (what: "lift" or "bridge:i")
static func made(n: int, what: String) -> bool:
	var ms: Array = F(n).get("moulds", [])
	for i in ms.size():
		if ms[i].makes == what and cast_done(n, i): return true
	return false


# ---------------------------------------------------------------- building a floor

static func build(zone: Zone) -> void:
	var n := num(zone)
	var f := F(n)
	w = {"next": 6.0, "pour": {}, "cooling": [], "moulds": [], "plugs": [], "furnace": null, "beat": 0.0, "ride": 0.0, "off_lift": not riding, "banks": [],
		"feeds": [], "doors": [], "patch": {}, "opening": 0.0,
		"bellows": [], "front": null, "lock": null, "try": -1.0, "whisper": 0.0,
		"mother": {}, "troughs": f.get("troughs", []).map(func(_t: Array) -> float: return 0.0), "trail": []}
	riding = false
	for r in f.walls:
		var b := box(r)
		zone.map.rects.append([b.position.x, b.position.y, b.size.x, b.size.y, Zone.TALL])
	for p in f.get("pillars", []): zone.map.circles.append([p[0] * ForgeData.T, p[1] * ForgeData.T, .8 * ForgeData.T, Zone.TALL])
	for h in f.get("heaps", []): zone.map.circles.append([h[0] * ForgeData.T, h[1] * ForgeData.T, h[2] * ForgeData.T, Zone.LOW])
	var fu: Vector2 = at(f.furnace.at)
	zone.map.circles.append([fu.x, fu.y, f.furnace.r * ForgeData.T, Zone.LOW])
	var lv: Vector2 = at(f.furnace.lever)
	zone.map.circles.append([lv.x, lv.y, .3 * ForgeData.T, Zone.LOW])
	for m in f.moulds:
		if m.makes == "lift": zone.map.circles.append([m.at[0] * ForgeData.T, m.at[1] * ForgeData.T, 1.1 * ForgeData.T, Zone.LOW])
	if f.has("waystone"): zone.map.circles.append([f.waystone[0] * ForgeData.T, f.waystone[1] * ForgeData.T, .4 * ForgeData.T, Zone.LOW])
	for i in f.get("feeds", []).size():
		var fe: Dictionary = f.feeds[i]
		zone.map.circles.append([fe.at[0] * ForgeData.T, fe.at[1] * ForgeData.T, fe.r * ForgeData.T, Zone.LOW])
		w.doors.append(null if fed(n, i) else _shut(zone, box(fe.door)))
	for b in f.get("bellows", []): zone.map.circles.append([b.at[0] * ForgeData.T, b.at[1] * ForgeData.T, .8 * ForgeData.T, Zone.LOW])
	if f.has("anvil"): zone.map.circles.append([f.anvil[0] * ForgeData.T, f.anvil[1] * ForgeData.T, 1.1 * ForgeData.T, Zone.LOW])
	if f.has("lock") and not _d().locks.has(n): w.lock = _shut(zone, box(f.lock.door))
	var view := Forge.new()
	view.name = "Forge"
	view.z_index = -10
	zone.add_child(view)
	var over := Over.new()
	over.z_index = 5
	zone.add_child(over)
	var dark := Dark.new()
	dark.z_index = 6
	zone.add_child(dark)
	var words := Words.new()
	words.z_index = 7
	words.visibility_layer = GameWorld.LABELS
	zone.add_child(words)
	_banks(zone)


## A piece of wall that can go away: the hidden door.
static func _shut(zone: Zone, b: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = Zone.L_WALK | Zone.L_MAGIC
	body.collision_mask = 0
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = b.size
	cs.shape = sh
	cs.position = b.get_center()
	body.add_child(cs)
	zone.add_child(body)
	return body


## The river's solid parts: all of it but the bridges already cast. Low, so magic flies over the lava.
static func _banks(zone: Zone) -> void:
	var n := num(zone)
	var f := F(n)
	for b in w.banks: b.queue_free()
	w.banks = []
	if not f.has("river"): return
	var river := box(f.river)
	var y := river.position.y
	var body := StaticBody2D.new()
	body.collision_layer = Zone.L_WALK
	body.collision_mask = 0
	var spans: Array = []
	for i in f.bridges.size():
		if made(n, "bridge:%d" % i): spans.append(box(f.bridges[i]))
	spans.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.y < b.position.y)
	spans.append(Rect2(0, river.end.y, 0, 0))
	for s: Rect2 in spans:
		if s.position.y > y:
			var cs := CollisionShape2D.new()
			var sh := RectangleShape2D.new()
			sh.size = Vector2(river.size.x, s.position.y - y)
			cs.shape = sh
			cs.position = Vector2(river.get_center().x, (y + s.position.y) / 2)
			body.add_child(cs)
		y = s.end.y
	zone.add_child(body)
	w.banks.append(body)


## The things fire can heat, as stand-ins in Run.E.
static func lay(world: GameWorld, zone: Zone) -> void:
	if not on(zone): return
	var n := num(zone)
	var f := F(n)
	w.furnace = {"e": Spire._stand_in(world, at(f.furnace.at), f.furnace.r, "furnace0"), "c": 0.0, "held": 0.0, "need": 1.0}
	for i in f.get("bellows", []).size():
		w.bellows.append({"e": Spire._stand_in(world, at(f.bellows[i].at), .9, "bellows%d" % i), "t": 0.0, "held": 0.0, "last": -9.0})
	if f.has("reach"): w.front = {"e": Spire._stand_in(world, at(f.furnace.at), .9, "front0"), "held": 0.0, "last": -9.0}
	for i in f.get("feeds", []).size():
		w.feeds.append({"e": Spire._stand_in(world, at(f.feeds[i].at), f.feeds[i].r, "feed%d" % i), "c": 0.0, "held": 0.0, "need": float(SpireData.WEIGHT.light)})
	for i in f.moulds.size():
		var m: Dictionary = f.moulds[i]
		w.moulds.append({"e": Spire._stand_in(world, at(m.at), m.r, "mould%d" % i), "c": 0.0, "held": 0.0, "need": float(SpireData.WEIGHT[m.weight]), "set": -1.0})
	for i in f.get("plugs", []).size():
		var p: Dictionary = f.plugs[i]
		# (one already melted leaves nothing for magic to strike)
		w.plugs.append({"e": null if plug_gone(n, i) else Spire._stand_in(world, along(f.channels[p.chan].pts, p.at) * ForgeData.T, .8, "plug%d" % i), "c": 0.0, "held": 0.0, "need": float(SpireData.WEIGHT[p.weight]), "pours": 0})


static func is_stand_in(e: Enemy) -> bool:
	return e.trouble.begins_with("mould") or e.trouble.begins_with("plug") or e.trouble.begins_with("feed") or e.trouble.begins_with("bellows") or e.trouble == "front0" or e.trouble == "furnace0"


static func _hot_thing(e: Enemy) -> Dictionary:
	for m in w.get("moulds", []) + w.get("plugs", []) + w.get("feeds", []) + ([w.furnace] if w.get("furnace") != null else []):
		if m.e == e: return m
	return {}


## Fire on a mould, a plug or the furnace heats it, by the same weights as wind on a mill.
static func hit(e: Enemy, el: String, form := "") -> void:
	if e.trouble.begins_with("bellows"):
		if el != "wind": return
		var b: Dictionary = w.bellows[int(e.trouble.substr(7))]
		if form in SpireData.HELD_FORMS: b.held = .35
		elif Run.time - b.last > SpireData.BLOW_GAP:
			b.last = Run.time
			b.t = minf(ForgeData.BLOW, b.t + ForgeData.BLOW_WIND * float(SpireData.IMPULSE.get(form, ForgeData.SPLASH)))
		return
	if el != "fire": return
	if e.trouble == "front0":
		if w.pour.is_empty(): return
		if form in SpireData.HELD_FORMS: w.front.held = .35
		elif Run.time - w.front.last > SpireData.BLOW_GAP:
			w.front.last = Run.time
			_warm(ForgeData.REHEAT * float(SpireData.IMPULSE.get(form, ForgeData.SPLASH)))
		return
	var m := _hot_thing(e)
	if m.is_empty(): return
	if form in SpireData.HELD_FORMS: m.held = .35
	elif Run.time - float(m.get("last", -9.0)) > SpireData.BLOW_GAP:
		m.last = Run.time
		m.c = minf(SpireData.MOMENTUM_MAX, m.c + float(SpireData.IMPULSE.get(form, ForgeData.SPLASH)))


## The running metal is good for that many more squares.
static func _warm(squares: float) -> void:
	w.pour.life = minf(F(num(Run.zone)).again, w.pour.life + squares)


# ---------------------------------------------------------------- channels

static func length(pts: Array) -> float:
	var L := 0.0
	for i in pts.size() - 1: L += Vector2(pts[i][0], pts[i][1]).distance_to(Vector2(pts[i + 1][0], pts[i + 1][1]))
	return L


## The point d squares along a channel (in squares).
static func along(pts: Array, d: float) -> Vector2:
	for i in pts.size() - 1:
		var a := Vector2(pts[i][0], pts[i][1])
		var b := Vector2(pts[i + 1][0], pts[i + 1][1])
		var L := a.distance_to(b)
		if d <= L: return a.lerp(b, d / L)
		d -= L
	return Vector2(pts[-1][0], pts[-1][1])


## The straight pieces of a channel's first d squares, in world units: [[a, b], ...].
static func pieces(pts: Array, d: float) -> Array:
	var out := []
	for i in pts.size() - 1:
		if d <= 0: break
		var a := Vector2(pts[i][0], pts[i][1])
		var b := Vector2(pts[i + 1][0], pts[i + 1][1])
		var L := a.distance_to(b)
		out.append([a * ForgeData.T, a.lerp(b, minf(1.0, d / L)) * ForgeData.T])
		d -= L
	return out


## The metal running now, as pieces.
static func running() -> Array:
	var out := []
	var f := F(num(Run.zone))
	for r in w.get("pour", {}).get("runs", []): out.append_array(pieces(f.channels[r.ch].pts, r.d))
	return out


## Would p burn? (Metal running in a channel; the river can't be reached.)
static func burns(zone: Zone, p: Vector2) -> bool:
	if not on(zone) or zone != Run.zone or w.get("pour", {}).is_empty(): return false
	for s in running():
		if Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < ForgeData.CHANNEL_W * ForgeData.T * .5: return true
	for s in spills():
		if p.distance_to(s[0]) < s[1] * .9: return true
	return false


## The metal lying spilt at a break now, as [centre, radius].
static func spills() -> Array:
	var out := []
	var f := F(num(Run.zone))
	for r in w.get("pour", {}).get("runs", []):
		if float(r.get("spill", 0.0)) <= 0: continue
		var b: Dictionary = f.breaks[int(String(f.channels[r.ch].to).substr(6))]
		out.append([at(b.at), b.r * ForgeData.T * sqrt(minf(1.0, r.spill / ForgeData.SPREAD))])
	return out


## The break a conjuring here would reach, as its number, or -1. Creating only: steel mends it, some fill it for a
## while, and the rest only show something (every element answers at a site).
static func answers(el: String, verb: String) -> int:
	if verb != "create" or not on(Run.zone): return -1
	var n := num(Run.zone)
	var bs: Array = F(n).get("breaks", [])
	for i in bs.size():
		if not mended(n, i) and Run.P.position.distance_to(at(bs[i].at)) < ForgeData.MEND_REACH: return i
	return -1


static func conjure(el: String, i: int) -> void:
	var n := num(Run.zone)
	if not on(Run.zone) or i >= F(n).get("breaks", []).size(): return
	var p := at(F(n).breaks[i].at)
	var id := "%d:%d" % [n, i]
	if mended(n, i): return
	if not _d().tries.has(id): _d().tries[id] = []
	var tried: Array = _d().tries[id]
	if el == "steel":
		var share: float = ForgeData.TRIES[mini(tried.size(), ForgeData.TRIES.size() - 1)]
		var gained := roundi(TroubleData.BASE.mastery * (1 + TroubleData.FIT_BONUS.perfect) * share)
		Rules.gain(el, gained)
		Run.txt(p.x, p.y - 44, T("+{n} {el} mastery").format({"n": gained, "el": T(MagicData.ELEMENTS[el].name)}), "#ffd76a", true)
		_d().mended.append("%d:%d" % [n, i])
		w.patch.erase(i)
		Sound.play("hit_steel", p)
		Save.save()
	else:
		if not tried.has(el): tried.append(el)
		if ForgeData.PATCH.has(el): w.patch[i] = el
		Save.save()
	Run.txt(p.x, p.y - 70, T(ForgeData.MENDED if el == "steel" else ForgeData.PATCH.get(el, ForgeData.NOTHING.get(el, ""))), MagicData.ELEMENTS[el].c, true)


static func turn_gate(i: int) -> void:
	var n := num(Run.zone)
	_d().gates["%d:%d" % [n, i]] = (gate_out(n, i) + 1) % F(n).gates[i].outs.size()
	Sound.play("latch", at(F(n).gates[i].at))
	Save.save()


## The next pour, now (after its warning): the lever, or fire on the furnace.
static func call_pour() -> void:
	if w.pour.is_empty() and w.next > ForgeData.WARN:
		w.next = ForgeData.WARN
		Sound.play("creak", at(F(num(Run.zone)).furnace.at))


## What the interact button would do at p: "sluice:i", "lever" or "".
static func near(zone: Zone, p: Vector2) -> String:
	var f := F(num(zone))
	for i in f.get("gates", []).size():
		if p.distance_to(at(f.gates[i].at)) < ForgeData.NEAR: return "sluice:%d" % i
	for i in f.get("bellows", []).size():
		if p.distance_to(at(f.bellows[i].at)) < ForgeData.NEAR: return "bellows:%d" % i
	return "lever" if p.distance_to(at(f.furnace.lever)) < ForgeData.NEAR else ""


static func use(what: String) -> void:
	if what == "lever": call_pour()
	elif what.begins_with("bellows:"):
		var i := int(what.substr(8))
		w.bellows[i].t = ForgeData.BLOW
		Sound.play("creak", w.bellows[i].e.position)
	else: turn_gate(int(what.substr(7)))


# ---------------------------------------------------------------- each frame

static func update(world: GameWorld, dt: float) -> void:
	var zone := world.zone
	if not on(zone) or w.is_empty() or w.furnace == null: return
	var n := num(zone)
	var f := F(n)
	var P := world.player
	_pour(n, f, dt)
	# creatures' fire heats what it touches, too: let one miss you
	for p in Run.PR:
		if p.team != "enemy" or p.el != "fire" or p.get("heated", false): continue
		for m in w.moulds + w.plugs + w.feeds + [w.furnace]:
			if m.e != null and Vector2(p.x, p.y).distance_to(m.e.position) < m.e.r + p.r:
				p.heated = true
				hit(m.e, "fire", p.form)
	for b in w.bellows:
		b.held = maxf(0, b.held - dt)
		b.t = minf(ForgeData.BLOW, b.t + dt) if b.held > 0 else maxf(0, b.t - dt)
	_whisper(n, f, dt)
	_mother(f, dt)
	_lock(n, f, dt)
	_heat(w.furnace, dt)
	if w.furnace.c >= w.furnace.need: call_pour()
	for m in w.feeds: _heat(m, dt)
	w.opening = maxf(0, w.opening - dt)
	for i in w.moulds.size(): _mould(zone, n, f, i, dt)
	for i in w.plugs.size():
		var m: Dictionary = w.plugs[i]
		if m.e == null: continue
		_heat(m, dt)
		if (m.c >= m.need or m.pours >= ForgeData.PLUG_POURS):
			_d().plugs.append("%d:%d" % [n, i])
			Run.ring(m.e.x, m.e.y, 50, "#ff9a3a", .5)
			Run.toast(T(ForgeData.PLUG_GONE), Color("#ffb070"))
			Save.save()
			m.e.no_death = true
			m.e.hp = 0.0
			m.e = null
	_hammers(f, dt)
	if f.has("waystone") and P.position.distance_to(at(f.waystone)) < ForgeData.NEAR * 1.3:
		if not _d().woken.has(zone.id):
			Sound.play("waystone", at(f.waystone))
			Run.toast(T(ForgeData.WAYSTONE), Color("#ffd9a8"))
			_d().woken.append(zone.id)
			var wp := at(f.waystone) + Vector2(0, ForgeData.T)
			_d().way = {"zone": zone.id, "x": wp.x, "y": wp.y}
			Save.save()
	_lift(world, n, f, dt)


# ---------------------------------------------------------------- the Forgemother

## "cold", "hot" or "cracked".
static func temper() -> String:
	var m: Dictionary = w.get("mother", {})
	if m.get("crack", 0.0) > 0: return "cracked"
	return "hot" if m.get("hot", false) else "cold"


static func is_mother(e: Body) -> bool:
	return e is Enemy and (e as Enemy).def.id == "forgemother" and w.get("mother", {}).get("e") == e


## Your magic on her: fire heats her, water and frost quench her while she is hot (Combat.hit_enemy).
static func strike_mother(e: Enemy, el: String, form) -> void:
	var m: Dictionary = w.mother
	var held: bool = form in SpireData.HELD_FORMS
	if el == "fire" or el == "water" or el == "frost":
		var kind := "heat" if el == "fire" else "quench"
		if held: m[kind + "_held"] = .35
		elif Run.time - m.get(kind + "_last", -9.0) > SpireData.BLOW_GAP:
			m[kind + "_last"] = Run.time
			_temper_by(kind, float(SpireData.IMPULSE.get(form, ForgeData.SPLASH)))
	if temper() == "cold" and Run.rand() < .15: Run.txt(e.x, e.y - e.r - 18, T(ForgeData.COLD_IRON), "#a9b0c0")


static func _temper_by(kind: String, v: float) -> void:
	var m: Dictionary = w.mother
	if m.crack > 0: return
	if kind == "heat": m.heat = minf(ForgeData.HEAT_MAX, m.heat + v)
	elif m.hot:
		m.quench += v
		if m.quench >= ForgeData.QUENCH: _crack()


static func _crack() -> void:
	var m: Dictionary = w.mother
	var e: Enemy = m.e
	m.merge({"crack": ForgeData.CRACK_SECS, "heat": 0.0, "quench": 0.0, "hot": false}, true)
	# (the stun is the fight's own reward: her resistance doesn't shorten it)
	e.stun = maxf(e.stun, ForgeData.CRACK_STUN)
	Sound.play("hit_steam", e.position)
	Sound.play("hit_steel", e.position)
	Run.shake = maxf(Run.shake, 5.0)
	Run.txt(e.x, e.y - e.r - 26, T(ForgeData.CRACKED), "#cfe9ff", true)
	for q in 3: Run.ring(e.x, e.y, 60 + 40 * q, "#e8f2f8", .5 + .15 * q)


static func _mother(f: Dictionary, dt: float) -> void:
	if not f.has("troughs"): return
	var m: Dictionary = w.mother
	if m.is_empty():
		for e: Enemy in Run.E:
			if e.def.id == "forgemother": m.merge({"e": e, "heat": 0.0, "quench": 0.0, "hot": false, "crack": 0.0, "fury": false, "dmg": e.dmg})
		if m.is_empty(): return
	for i in w.troughs.size(): w.troughs[i] = maxf(0, w.troughs[i] - dt)
	# the metal she leaves burns you, not her or hers
	for tr in w.trail: tr.t -= dt
	w.trail = w.trail.filter(func(tr: Dictionary) -> bool: return tr.t > 0)
	m.hurt = maxf(0, m.get("hurt", 0.0) - dt)
	if m.hurt <= 0 and Run.P.iframes <= 0 and w.trail.any(func(tr: Dictionary) -> bool: return Run.P.position.distance_to(tr.p) < ForgeData.TRAIL_R + Run.P.r * .5):
		m.hurt = .5
		Combat.deal(Run.P, Run.P.max * ForgeData.TRAIL_HURT, Combat.C("fire"), false)
	if not is_instance_valid(m.e) or m.e.hp <= 0: return
	var e: Enemy = m.e
	var was := temper()
	m.crack = maxf(0, m.crack - dt)
	for s in running():
		if m.crack <= 0 and Geometry2D.get_closest_point_to_segment(e.position, s[0], s[1]).distance_to(e.position) < ForgeData.HEAT_NEAR * ForgeData.T:
			_temper_by("heat", ForgeData.HEAT_POUR * dt)
			break
	for kind in ["heat", "quench"]:
		if m.get(kind + "_held", 0.0) > 0:
			m[kind + "_held"] -= dt
			_temper_by(kind, SpireData.HELD * dt)
	m.heat = maxf(0, m.heat - ForgeData.HEAT_DECAY * dt)
	m.quench = maxf(0, m.quench - ForgeData.HEAT_DECAY * dt)
	if not m.hot and m.crack <= 0 and m.heat >= ForgeData.HEAT_HOT:
		m.merge({"hot": true, "quench": 0.0, "at": e.position}, true)
		Sound.play("hit_fire", e.position)
		Run.ring(e.x, e.y, 90, "#ff7a2a", .5)
		Run.txt(e.x, e.y - e.r - 26, T(ForgeData.RED_HOT), "#ffb070", true)
	elif m.hot and m.heat < ForgeData.HEAT_COLD: m.hot = false
	if m.hot:
		if e.position.distance_to(m.at) > ForgeData.TRAIL_GAP:
			w.trail.append({"p": m.at, "t": ForgeData.TRAIL_SECS})
			m.at = e.position
		for i in f.troughs.size():
			if w.troughs[i] <= 0 and box(f.troughs[i]).grow(e.r * .4).has_point(e.position):
				w.troughs[i] = ForgeData.TROUGH_BACK
				_crack()
				break
	var now := temper()
	e.sp = ForgeData.PACE[now]
	e.dmg = m.dmg * ForgeData.HITS[now]
	if e.aggro: e.cd -= dt * (ForgeData.CLOCK[now] - 1.0)
	if not m.fury and e.hp < e.max * ForgeData.FURY:
		m.fury = true
		w.next = minf(w.next, 2.0)
		Sound.play("thunder")
		Run.shake = maxf(Run.shake, 5.0)
		Run.toast(T(ForgeData.FURY_LINE), Color("#ffb070"))


## A secret's small sign to whoever comes close: glints of steel run along the channel's missing piece.
static func _whisper(n: int, f: Dictionary, dt: float) -> void:
	w.whisper = maxf(0, w.whisper - dt)
	for i in f.get("breaks", []).size():
		var b: Dictionary = f.breaks[i]
		if w.whisper > 0 or mended(n, i) or Run.P.position.distance_to(at(b.at)) > ForgeData.WHISPER_REACH: continue
		w.whisper = ForgeData.WHISPER
		var ch: Dictionary = f.channels[int(b.next)]
		var a := at(ch.pts[0])
		var z := along(ch.pts, ch.gone) * ForgeData.T
		var o := (z - a).normalized().orthogonal() * ForgeData.T * .45
		for sd in [-1, 1]: ConjureFX.whisper("steel", a + o * sd, z + o * sd)


## The door that wants three shapes: with three pieces in, they turn; right, it opens for good; wrong, all drop back.
static func _lock(n: int, f: Dictionary, dt: float) -> void:
	if not f.has("lock") or _d().locks.has(n): return
	var here := pieces_in(n)
	if here.size() < f.lock.shapes.size(): return
	if w.try < 0: w.try = ForgeData.TRY
	w.try -= dt
	if w.try > 0: return
	w.try = -1.0
	var c := box(f.lock.door).get_center()
	Run.shake = maxf(Run.shake, 4.0)
	if here.all(func(i: int) -> bool: return shape_of(f, i) in f.lock.shapes):
		_d().locks.append(n)
		w.opening = ForgeData.OPENING
		if w.lock != null: w.lock.queue_free()
		w.lock = null
		Sound.play("grille", c)
		Run.toast(T(ForgeData.LOCK_OPEN), Color("#ffd9a8"))
	else:
		_d().keys = _d().keys.filter(func(k: String) -> bool: return not k.begins_with("%d:" % n))
		for m in w.moulds:
			m.c = 0.0
			m.set = -1.0
		Sound.play("hit_steel", c)
		Run.toast(T(ForgeData.LOCK_NO), Color("#c99a66"))
	Save.save()


static func shape_of(f: Dictionary, i: int) -> String: return String(f.moulds[i].makes).substr(4)


## The moulds whose pieces are in the door, in the order they came.
static func pieces_in(n: int) -> Array:
	return _d().keys.filter(func(k: String) -> bool: return k.begins_with("%d:" % n)).map(func(k: String) -> int: return int(k.get_slice(":", 1)))


static func _heat(m: Dictionary, dt: float) -> void:
	if m.held > 0:
		m.held -= dt
		m.c = minf(SpireData.MOMENTUM_MAX, m.c + SpireData.HELD * dt)
	m.c = maxf(0, m.c - SpireData.DECAY * dt)


## The furnace's beat, and the metal finding its way.
static func _pour(n: int, f: Dictionary, dt: float) -> void:
	for c in w.cooling: c.t -= dt
	w.cooling = w.cooling.filter(func(c: Dictionary) -> bool: return c.t > 0)
	var po: Dictionary = w.pour
	if po.is_empty():
		w.next -= dt
		if w.next <= 0:
			w.pour = {"runs": [{"ch": 0, "d": 0.0, "done": false}], "hold": ForgeData.HOLD, "life": float(f.get("reach", 1e9)), "passed": []}
			Sound.play("hit_fire", at(f.furnace.at))
			Run.shake = maxf(Run.shake, 2.0)
		return
	if w.front != null:
		var fr: Dictionary = po.runs[-1]
		w.front.e.position = along(f.channels[fr.ch].pts, fr.d) * ForgeData.T
		w.front.held = maxf(0, w.front.held - dt)
		if w.front.held > 0: _warm(ForgeData.REHEAT * SpireData.HELD * dt)
	var busy := false
	for r in po.runs.duplicate():
		var ch: Dictionary = f.channels[r.ch]
		var L := length(ch.pts)
		if not r.done:
			busy = true
			var go: float = f.get("speed", ForgeData.SPEED) * dt
			var d: float = r.d + go
			# far from the furnace the metal goes cold, unless bellows blow on it as it goes by
			po.life -= go
			for i in w.bellows.size():
				if po.passed.has(i) or absf(d - f.bellows[i].d) > 2.0 or w.bellows[i].t <= 0: continue
				po.passed.append(i)
				po.life = maxf(po.life, f.again)
				Sound.play("hit_fire", w.bellows[i].e.position)
				Run.ring(w.bellows[i].e.x, w.bellows[i].e.y - ForgeData.T * 1.7, 60, "#ffc24a", .4)
			if po.life <= 0:
				d = r.d
				r.done = true
				var cp := along(ch.pts, d) * ForgeData.T
				Run.txt(cp.x, cp.y - 30, T(ForgeData.COLD), "#c99a66", true)
			# slag in the way holds it, and is worn by it
			for i in f.get("plugs", []).size():
				var p: Dictionary = f.plugs[i]
				if p.chan == r.ch and not plug_gone(n, i) and d >= p.at - .8:
					d = p.at - .8
					r.done = true
					w.plugs[i].pours += 1
					w.plugs[i].c = maxf(w.plugs[i].c, w.plugs[i].need * .6)
			r.d = minf(d, L)
			if r.d >= L:
				r.done = true
				var to: String = ch.to
				if to.begins_with("gate:"):
					var gi := int(to.substr(5))
					for o in f.gates[gi].outs:
						if w.mother.get("fury", false) or int(o) == int(f.gates[gi].outs[gate_out(n, gi)]): po.runs.append({"ch": int(o), "d": 0.0, "done": false})
				elif to.begins_with("break:"):
					var bi := int(to.substr(6))
					if mended(n, bi): po.runs.append({"ch": int(f.breaks[bi].next), "d": 0.0, "done": false})
					else:
						r.spill = .01
						if w.patch.has(bi):
							var bp := at(f.breaks[bi].at)
							var el: String = w.patch[bi]
							w.patch.erase(bi)
							Sound.play("hit_steam" if el == "frost" else "hit_fire", bp)
							Run.ring(bp.x, bp.y, 70, MagicData.ELEMENTS[el].c, .5)
							Run.txt(bp.x, bp.y - 70, T(ForgeData.GIVES[el]), MagicData.ELEMENTS[el].c, true)
				elif to.begins_with("feed:"): _feed(n, f, int(to.substr(5)))
		elif r.has("spill"): r.spill += dt
		elif r.d >= L and String(ch.to).begins_with("mould:"): w.moulds[int(ch.to.substr(6))].c = SpireData.MOMENTUM_MAX
	if busy: return
	po.hold -= dt
	if po.hold <= 0:
		for r in po.runs: w.cooling.append({"ch": r.ch, "d": r.d, "t": ForgeData.COOL, "spill": r.get("spill", 0.0)})
		w.pour = {}
		w.next = ForgeData.FURY_IDLE if w.mother.get("fury", false) else ForgeData.IDLE


## Metal in the empty furnace: it wakes, and the hidden door slides open for good.
static func _feed(n: int, f: Dictionary, i: int) -> void:
	w.feeds[i].c = SpireData.MOMENTUM_MAX
	if fed(n, i): return
	_d().fed.append("%d:%d" % [n, i])
	var c := at(f.feeds[i].at)
	Run.ring(c.x, c.y, 90, "#ffc24a", .7)
	Run.shake = maxf(Run.shake, 5.0)
	Sound.play("grille", box(f.feeds[i].door).get_center())
	Run.toast(T(ForgeData.FED), Color("#ffd9a8"))
	w.opening = ForgeData.OPENING
	if w.doors[i] != null: w.doors[i].queue_free()
	w.doors[i] = null
	Save.save()


## A mould: hot enough, its metal melts and then sets into what it makes.
static func _mould(zone: Zone, n: int, f: Dictionary, i: int, dt: float) -> void:
	var m: Dictionary = w.moulds[i]
	_heat(m, dt)
	if cast_done(n, i): return
	if m.set < 0:
		if m.c >= m.need:
			m.set = ForgeData.SET
			Sound.play("hit_steam", m.e.position)
			Run.ring(m.e.x, m.e.y, m.e.r + 20, "#ffd27a", .4)
		return
	m.set -= dt
	if m.set > 0: return
	var mk: String = f.moulds[i].makes
	if mk.begins_with("key:"):
		# its piece goes up to the door (no more than the door can hold)
		if _d().locks.has(n) or pieces_in(n).size() >= f.lock.shapes.size():
			m.set = -1.0
			m.c = 0.0
			return
		_d().keys.append("%d:%d" % [n, i])
		m.set = -1.0
		Sound.play("latch", box(f.lock.door).get_center())
		Save.save()
		return
	_d().cast.append("%d:%d" % [n, i])
	Run.shake = maxf(Run.shake, 4.0)
	if mk == "lift":
		Sound.play("grille", at(f.down.at))
		Run.toast(T(ForgeData.CAST_LIFT), Color("#ffd9a8"))
	else:
		Sound.play("drawbridge", m.e.position)
		_banks(zone)
		Run.toast(T(ForgeData.CAST_BRIDGE), Color("#ffd9a8"))
	Save.save()


## Where hammer h is in its beat: 0 to 1, striking at 1.
static func beat(h: Dictionary) -> float: return fmod(w.get("beat", 0.0) / ForgeData.BEAT + 1.0 - float(h.off), 1.0)


static func _hammers(f: Dictionary, dt: float) -> void:
	if not f.has("hammers"): return
	var before: Array = f.hammers.map(func(h: Dictionary) -> float: return beat(h))
	w.beat += dt
	for i in f.hammers.size():
		var h: Dictionary = f.hammers[i]
		if beat(h) >= before[i]: continue
		var c := at(h.at)
		var r := Rect2(c - Vector2(h.w, h.h) * ForgeData.T / 2, Vector2(h.w, h.h) * ForgeData.T)
		if Run.P.position.distance_to(c) < 900:
			Sound.play("hit_steel", c)
			Run.shake = maxf(Run.shake, 1.5)
		for e: Body in [Run.P] + Run.E:
			if e.hp <= 0 or not r.has_point(e.position): continue
			if e == Run.P:
				if e.iframes > 0: continue
				Combat.deal(e, e.max * ForgeData.CRUSH, Color("#c8ccd4"), false)
			else:
				if e.trouble != "": continue
				Combat.deal(e, e.max * ForgeData.CRUSH_FOE * (.2 if e.tier == "boss" else 1.0), Color("#c8ccd4"), false)
			Combat.stun_e(e, ForgeData.CRUSH_STUN)


## The lift: stand still on it to ride. It is free once its counterweight is cast (or, with none on this floor, always).
static func lift_free(n: int) -> bool:
	return made(n, "lift") or not F(n).get("moulds", []).any(func(m: Dictionary) -> bool: return m.makes == "lift")


static func way_free(n: int, way: String) -> bool:
	if way == "out": return not Run.E.any(func(e: Enemy) -> bool: return e.tier == "boss" and e.hp > 0)
	return way == "up" or lift_free(n)


static func _lift(world: GameWorld, n: int, f: Dictionary, dt: float) -> void:
	var P := world.player
	var way := ""
	for k in ["down", "up", "out"]:
		if f.has(k) and P.position.distance_to(at(f[k].at)) < 1.7 * ForgeData.T: way = k
	if way == "": w.off_lift = true
	if way == "" or not w.off_lift or P.move != Vector2.ZERO or not way_free(n, way):
		w.ride = 0.0
		return
	w.ride += dt
	if w.ride < ForgeData.RIDE: return
	Sound.play("grille", P.position)
	if way == "out":
		var out: Dictionary = WorldData.DUNGEONS.filter(func(x: Dictionary) -> bool: return x.key == "forge")[0].out
		world.enter_zone(out.zone, Vector2(out.x, out.y))
		return
	var to := n + (1 if way == "down" else -1)
	riding = true
	world.enter_zone(F(to).zone, at(F(to)["up" if way == "down" else "down"].at))


## Where you wake after falling here: the last waystone you woke, if it is in the Forge.
static func waystone_back(zone_id: String) -> Dictionary: return _d().way if zone_id.begins_with("forge") else {}


# ---------------------------------------------------------------- drawing (until the Cartographer's pieces come)

const FLOOR := Color("#4a3c36")
const FLOOR2 := Color("#443731")
const WALL := Color("#241b18")
const WALL_TOP := Color("#372a25")
const IRON := Color("#6d6a70")
const IRON_D := Color("#37353b")
const CRUST := Color("#1d1513")
const LAVA := Color("#ff6a1e")
const HOT := Color("#ffc24a")


func _process(_dt: float) -> void: queue_redraw()


## Cold grey to red to white, by heat 0 to 1.
static func glow(k: float) -> Color:
	if k <= .5: return Color("#5a5a62").lerp(Color("#d8401c"), k * 2)
	return Color("#d8401c").lerp(Color("#ffe6a0"), (k - .5) * 2)


func _shade(p: Vector2, s: Vector2) -> void: draw_rect(Rect2(p + Vector2(8, 10), s), Color(0, 0, 0, .35))


func _draw() -> void:
	var zone: Zone = get_parent()
	if zone != Run.zone or w.get("furnace") == null: return
	var n := num(zone)
	var f := F(n)
	var S := ForgeData.T
	# flagstones, two by two squares, a little uneven
	draw_rect(Rect2(Vector2.ZERO, zone.size), FLOOR)
	for gx in range(0, int(f.size[0]), 2):
		for gy in range(0, int(f.size[1]), 2):
			var fr := absf(fmod(sin(gx * 12.9898 + gy * 78.233) * 43758.5453, 1.0))
			var r := Rect2(gx * S + 1.5, gy * S + 1.5, 2 * S - 3, 2 * S - 3)
			draw_rect(r, FLOOR.lerp(FLOOR2, fr).darkened(fr * .12))
			if fr > .7: draw_line(r.position + Vector2(r.size.x * fr * .5, 0), r.position + Vector2(r.size.x * .6, r.size.y * .55), Color("#332824"), 2)
	if f.has("river"): _river(n, f)
	# the channels: cut into the floor, dry or cooling, then the metal running
	for ci in f.channels.size():
		var ch: Dictionary = f.channels[ci]
		var skip: float = ch.get("gone", 0.0)
		if skip <= 0:
			for s in pieces(ch.pts, 999.0): _groove(s[0], s[1])
		else: _groove(along(ch.pts, skip) * S, at(ch.pts[-1]))
	for i in f.get("breaks", []).size(): _break(n, f, i)
	for ch in f.channels:
		if ch.to == "pit":
			var pp := at(ch.pts[-1])
			draw_circle(pp, 1.7 * S, Color("#2c211d"))
			draw_circle(pp, 1.4 * S, CRUST)
	for c in w.cooling:
		var k: float = c.t / ForgeData.COOL
		for s in pieces(f.channels[c.ch].pts, c.d): _metal(s[0], s[1], CRUST.lerp(Color("#c23a14"), k), Color(1, .5, .2, k * .4))
		if c.spill > 0:
			var b: Dictionary = f.breaks[int(String(f.channels[c.ch].to).substr(6))]
			_spill(at(b.at), b.r * S, CRUST.lerp(Color("#c23a14"), k), Color(1, .5, .2, k * .4))
	# (going cold, it reddens and darkens)
	var warm: float = clampf(w.pour.get("life", 1e9) / 16.0, 0, 1)
	for s in running():
		_metal(s[0], s[1], Color("#7a200c").lerp(LAVA, warm), Color("#c23a14").lerp(HOT, warm))
	for i in f.get("bellows", []).size(): _draw_bellows(f, i)
	if f.has("lock"): _draw_lock(n, f)
	if f.has("troughs"): _draw_anvil(f)
	for s in spills(): _spill(s[0], s[1], LAVA, HOT)
	for r in w.pour.get("runs", []):
		var ch: Dictionary = f.channels[r.ch]
		if ch.to == "pit" and r.done: draw_circle(at(ch.pts[-1]), 1.25 * S, LAVA)
	for i in f.get("plugs", []).size():
		if plug_gone(n, i): continue
		var m: Dictionary = w.plugs[i]
		var k: float = clampf(m.c / m.need, 0, 1)
		for q in 5: draw_circle(m.e.position + Vector2.from_angle(q * 1.3) * S * .32, S * (.36 + .05 * (q % 2)), glow(k * .8).darkened(.25 - .05 * q))
	_furnace(f)
	for i in f.get("feeds", []).size(): _draw_feed(n, f, i)
	for i in f.moulds.size(): _draw_mould(n, f, i)
	for i in f.get("gates", []).size(): _gate(n, f, i)
	for k in ["down", "up", "out"]:
		if f.has(k): _draw_lift(n, f, k)
	for h in f.get("hammers", []):
		# the anvil plate it strikes; its edge reddens as the blow comes
		var hb := Rect2(at(h.at) - Vector2(h.w, h.h) * S / 2, Vector2(h.w, h.h) * S)
		var left: float = (1.0 - beat(h)) * ForgeData.BEAT
		draw_rect(hb, IRON_D)
		draw_rect(hb.grow(-6), Color("#48454d"))
		if left < ForgeData.BEAT_WARN:
			draw_rect(hb, Color(0, 0, 0, .5 * (1 - left / ForgeData.BEAT_WARN)))
			draw_rect(hb, Color("#ff5a3a"), false, 4)
	if f.has("waystone"):
		var a := at(f.waystone)
		var awake: bool = _d().woken.has(zone.id)
		draw_circle(a + Vector2(5, 7), .5 * S, Color(0, 0, 0, .35))
		draw_circle(a, .5 * S, Color("#5a5560"))
		draw_circle(a, .28 * S, Color("#9fe6c8") if awake else Color("#3a3840"))
	for h in f.get("heaps", []):
		var c := at(h)
		draw_circle(c + Vector2(7, 9), h[2] * S, Color(0, 0, 0, .35))
		for q in 7: draw_circle(c + Vector2.from_angle(q * 2.4) * h[2] * S * .5, h[2] * S * .5, Color("#3b3432").lightened(.03 * q))
	for r in f.walls:
		var b := box(r)
		_shade(b.position, b.size)
	for r in f.walls:
		var b := box(r)
		draw_rect(b, WALL)
		draw_rect(b.grow(-5), WALL_TOP)
	for p in f.get("pillars", []):
		var c := at(p)
		draw_circle(c + Vector2(9, 12), .85 * S, Color(0, 0, 0, .4))
		draw_circle(c, .85 * S, WALL)
		draw_circle(c, .7 * S, WALL_TOP)
		draw_arc(c, .5 * S, 0, TAU, 24, IRON_D, 5, true)


## A puddle of metal, uneven at its edge.
func _spill(c: Vector2, r: float, col: Color, core: Color) -> void:
	for ring in [[1.0, col], [.55, core]]:
		var pts := PackedVector2Array()
		for q in 28:
			var a := q * TAU / 28
			pts.append(c + Vector2.from_angle(a) * r * ring[0] * (.86 + .1 * sin(a * 3 + 1) + .06 * sin(a * 7)))
		draw_colored_polygon(pts, ring[1])


## The missing piece of a channel: broken lips at both ends and bits of it about, whatever fills it, or steel.
func _break(n: int, f: Dictionary, i: int) -> void:
	var S := ForgeData.T
	var b: Dictionary = f.breaks[i]
	var ch: Dictionary = f.channels[int(b.next)]
	var a := at(ch.pts[0])
	var z := along(ch.pts, ch.gone) * S
	var d := (z - a).normalized()
	var o := d.orthogonal()
	if mended(n, i):
		_groove(a, z)
		# the new piece is bright steel, riveted at its ends
		for sd in [-1, 1]:
			var e: Vector2 = o * sd * (S * .5 + 3)
			draw_line(a + e, z + e, Color("#aab4c4"), 9)
			for q in 4: draw_circle(a.lerp(z, (q + .5) / 4) + e, 3, Color("#5f6878"))
		return
	# scorched floor from old spills
	_spill(at(b.at), b.r * S, Color(.1, .06, .05, .55), Color(.08, .04, .03, .4))
	if w.patch.has(i):
		var pc := Color(MagicData.ELEMENTS[w.patch[i]].c).darkened(.25)
		_groove(a, z)
		for sd in [-1, 1]:
			for q in 9: draw_circle(a.lerp(z, q / 8.0) + o * sd * S * (.6 + .05 * (q % 2)), S * (.24 + .05 * ((q * 2 + sd) % 3)), pc.darkened(.3))
			for q in 9: draw_circle(a.lerp(z, q / 8.0) + o * sd * S * (.58 + .05 * (q % 2)) - Vector2(3, 4), S * (.19 + .05 * ((q * 2 + sd) % 3)), pc.lightened(.04 * (q % 3)))
		return
	for e in [[a, d], [z, -d]]:
		for sd in [-1.0, 0.0, 1.0]:
			var bp: Vector2 = e[0] + o * sd * S * .4
			draw_colored_polygon(PackedVector2Array([bp - o * 11, bp + o * 11, bp + e[1] * (14 + 10 * absf(sd)) + o * 4]), Color("#2c211d"))
	for q in 7:
		var p := at(b.at) + Vector2.from_angle(q * 2.2 + .6) * S * (.5 + .16 * q)
		draw_set_transform(p, q * 1.7)
		draw_rect(Rect2(-11, -6, 22, 12), Color(0, 0, 0, .3))
		draw_rect(Rect2(-12, -8, 22, 12), Color("#5b4a42").darkened(.05 * (q % 3)))
		draw_set_transform(Vector2.ZERO)


## The second furnace: small, cold and empty until it is fed; then it burns low for good.
func _draw_feed(n: int, f: Dictionary, i: int) -> void:
	var S := ForgeData.T
	var c := at(f.feeds[i].at)
	var R: float = f.feeds[i].r * S
	var m: Dictionary = w.feeds[i]
	draw_circle(c + Vector2(9, 12), R, Color(0, 0, 0, .4))
	draw_circle(c, R, Color("#3a2e2a"))
	for q in 10: draw_line(c + Vector2.from_angle(q * TAU / 10) * R * .72, c + Vector2.from_angle(q * TAU / 10) * R, Color("#241b18"), 4)
	draw_circle(c, R * .7, IRON_D.lerp(glow(.5), clampf(m.c / m.need, 0, 1) * .6))
	draw_circle(c, R * .54, Color("#141010"))
	if fed(n, i):
		var k: float = maxf(.35 + .05 * sin(Run.time * 5), m.c / SpireData.MOMENTUM_MAX)
		draw_circle(c, R * .54, Color("#7a200c").lerp(HOT, k))
		draw_circle(c, R * .28, Color("#c23a14").lerp(Color("#fff0c0"), k))


func _groove(a: Vector2, b: Vector2) -> void:
	var W := ForgeData.CHANNEL_W * ForgeData.T
	draw_line(a, b, Color("#2c211d"), W + 12)
	draw_circle(b, (W + 12) / 2, Color("#2c211d"))
	draw_line(a, b, CRUST, W - 6)
	draw_circle(b, (W - 6) / 2, CRUST)


func _metal(a: Vector2, b: Vector2, c: Color, core: Color) -> void:
	var W := ForgeData.CHANNEL_W * ForgeData.T - 6
	draw_line(a, b, c, W)
	draw_circle(b, W / 2, c)
	draw_line(a, b, core, W * (.38 + .08 * sin(Run.time * 7 + a.x)))


func _river(n: int, f: Dictionary) -> void:
	var r := box(f.river)
	draw_rect(r.grow_individual(10, 0, 10, 0), Color("#1d1513"))
	draw_rect(r, Color("#d9480f"))
	for i in 46:
		var fr := absf(fmod(sin(i * 91.7) * 43758.5453, 1.0))
		var y := r.position.y + fmod(fr * r.size.y + Run.time * (18 + 14 * absf(sin(i * 3.1))), r.size.y)
		var x := r.position.x + (.08 + .84 * absf(fmod(sin(i * 37.3) * 9311.7, 1.0))) * r.size.x
		draw_line(Vector2(x, y), Vector2(x + 8 * sin(i), minf(r.end.y, y + 46 + 40 * fr)), Color("#ff9a34") if i % 3 else Color("#8f2a0a"), 9 + 8 * fr)


func _draw_mould(n: int, f: Dictionary, i: int) -> void:
	var S := ForgeData.T
	var m: Dictionary = w.moulds[i]
	var mk: String = f.moulds[i].makes
	var done := cast_done(n, i)
	var k: float = 1.0 if m.set >= 0 else clampf(m.c / m.need, 0, 1)
	if m.set >= 0: k = maxf(.35, m.set / ForgeData.SET)
	if done: k = clampf(m.c / SpireData.MOMENTUM_MAX, 0, 1) * .8
	if mk.begins_with("key:"):
		var kc: Vector2 = m.e.position
		draw_rect(Rect2(kc - Vector2(1.6, 1.6) * S + Vector2(7, 9), Vector2(3.2, 3.2) * S), Color(0, 0, 0, .35))
		draw_rect(Rect2(kc - Vector2(1.6, 1.6) * S, Vector2(3.2, 3.2) * S), IRON_D)
		draw_rect(Rect2(kc - Vector2(1.45, 1.45) * S, Vector2(2.9, 2.9) * S), Color("#48454d"))
		_shape(mk.substr(4), kc, 1.15 * S, CRUST)
		# empty once its piece has gone; else cold scrap, or metal taking the shape
		if not done: _shape(mk.substr(4), kc, 1.0 * S, glow(k) if k > .05 else Color("#605d66"))
		return
	if mk == "lift":
		var c: Vector2 = m.e.position
		draw_rect(Rect2(c - Vector2(1.5, 1.2) * S + Vector2(7, 9), Vector2(3, 2.4) * S), Color(0, 0, 0, .35))
		draw_rect(Rect2(c - Vector2(1.5, 1.2) * S, Vector2(3, 2.4) * S), IRON_D)
		draw_rect(Rect2(c - Vector2(1.25, .95) * S, Vector2(2.5, 1.9) * S), CRUST)
		draw_circle(c, .85 * S, glow(k))
		if not done and k < .1:
			for q in 5: draw_rect(Rect2(c + Vector2.from_angle(q * 1.9) * S * .45 - Vector2(9, 5), Vector2(18, 10)), Color("#77757e"))
		# the chain from the weight to the lift
		var to := at(f.down.at)
		draw_dashed_line(c + Vector2(1.5 * S, 0), to + (c - to).normalized() * 1.9 * S, IRON if done else IRON_D.lightened(.1), 5, 10)
		return
	var b := box(f.bridges[int(mk.substr(7))])
	if done or m.set >= 0:
		draw_rect(Rect2(b.position + Vector2(0, 8), b.size), Color(0, 0, 0, .4))
		var col := Color("#75727a").lerp(glow(maxf(.5, k)), k if m.set >= 0 else k * .7)
		draw_rect(b.grow_individual(8, 0, 8, 0), col.darkened(.3))
		draw_rect(b.grow_individual(8, -6, 8, -6), col)
		for q in 6: draw_line(b.position + Vector2((q + .5) * S, 8), b.position + Vector2((q + .5) * S, b.size.y - 8), col.darkened(.2), 3)
	else:
		# the mould: an iron trough hung over the lava, old scrap lying in it
		draw_rect(b, IRON_D, false, 9)
		for q in 4: draw_line(b.position + Vector2(q * 2 * S, 0), b.position + Vector2(q * 2 * S, b.size.y), IRON_D, 7)
		for q in 9:
			var sp := b.position + Vector2((.5 + .62 * q) * S, (.8 + 1.4 * absf(sin(q * 2.3))) * S)
			draw_rect(Rect2(sp - Vector2(13, 7), Vector2(26, 14)), glow(k).lightened(.05 * (q % 3)))


## The pieces' shapes, as outlines round their middle.
static func outline(shape: String, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match shape:
		"star5", "star6":
			var k := 5 if shape == "star5" else 6
			for q in k * 2: pts.append(Vector2.from_angle(-PI / 2 + q * PI / k) * r * (1.0 if q % 2 == 0 else (.45 if k == 5 else .58)))
		"crescent":
			for q in 21: pts.append(Vector2.from_angle(lerpf(PI * .32, PI * 1.68, q / 20.0)) * r)
			for q in 21: pts.append(Vector2(r * .38, 0) + Vector2.from_angle(lerpf(PI * 1.62, PI * .38, q / 20.0)) * r * .78)
		"drop":
			for q in 21: pts.append(Vector2(0, r * .28) + Vector2.from_angle(lerpf(-PI * .12, PI * 1.12, q / 20.0)) * r * .7)
			pts.append(Vector2(0, -r))
		_:
			for q in 32: pts.append(Vector2.from_angle(q * TAU / 32) * r)
	return pts


func _shape(shape: String, c: Vector2, r: float, col: Color, turn := 0.0) -> void:
	draw_set_transform(c, turn)
	if shape == "ring": draw_arc(Vector2.ZERO, r * .72, 0, TAU, 40, col, r * .5, true)
	else: draw_colored_polygon(outline(shape, r), col)
	draw_set_transform(Vector2.ZERO)


## The door and its three recesses; pieces sit in their own, and a wrong one hangs askew in one that is left.
func _draw_lock(n: int, f: Dictionary) -> void:
	var S := ForgeData.T
	var b := box(f.lock.door)
	var open: bool = _d().locks.has(n)
	var slide: float = (1.0 - clampf(w.opening / ForgeData.OPENING, 0, 1)) if open else 0.0
	for sd in [-1, 1]:
		var half := Rect2(b.position + Vector2(b.size.x / 2 if sd > 0 else 0.0, 0), Vector2(b.size.x / 2, b.size.y))
		half.position.x += sd * slide * b.size.x * .46
		draw_rect(half, IRON_D)
		draw_rect(half.grow(-5), IRON.darkened(.15))
	# the plate over the threshold, where you read what it wants
	var shapes: Array = f.lock.shapes
	var here := pieces_in(n)
	var left := range(shapes.size())
	var seat := {}
	for i in here:
		var s: int = shapes.find(shape_of(f, i))
		if s >= 0:
			seat[s] = i
			left.erase(s)
	for i in here:
		if not shapes.has(shape_of(f, i)) and not left.is_empty(): seat[left.pop_front()] = i
	for s in shapes.size():
		var c := Vector2(b.get_center().x + (s - 1) * 2.3 * S, b.end.y + 1.35 * S)
		draw_circle(c + Vector2(4, 5), 1.02 * S, Color(0, 0, 0, .35))
		draw_circle(c, 1.02 * S, IRON_D)
		draw_circle(c, .9 * S, Color("#57535c"))
		_shape(shapes[s], c, .68 * S, CRUST)
		if seat.has(s):
			var sh := shape_of(f, seat[s])
			var turn: float = (ForgeData.TRY - w.try) * 3.0 if w.try >= 0 else 0.0
			var right: bool = sh == shapes[s]
			_shape(sh, c, .62 * S, Color("#e2b25a") if right else Color("#b0603c"), turn if right else .5)


## The Forgemother's floor: her quenching pools, her anvil, and the metal she leaves behind her.
func _draw_anvil(f: Dictionary) -> void:
	var S := ForgeData.T
	for i in f.troughs.size():
		var b := box(f.troughs[i])
		var full: float = 1.0 - w.troughs[i] / ForgeData.TROUGH_BACK
		draw_rect(b.grow(9), IRON_D)
		draw_rect(b.grow(3), Color("#25282e"))
		if full > .02:
			var u := b.grow(-b.size.x * .3 * (1 - full))
			draw_rect(u, Color("#28587c", .35 + .6 * full))
			for q in 4:
				var y := u.position.y + u.size.y * (q + .5) / 4 + 4 * sin(Run.time * 1.6 + q * 2)
				draw_line(Vector2(u.position.x + 12 + 10 * (q % 2), y), Vector2(u.end.x - 18 - 14 * ((q + 1) % 2), y), Color("#8cc4e6", .5 * full), 2, true)
	for tr in w.trail:
		var k: float = clampf(tr.t / ForgeData.TRAIL_SECS, 0, 1)
		draw_circle(tr.p, ForgeData.TRAIL_R, CRUST.lerp(Color("#e24a14"), k))
		draw_circle(tr.p + Vector2(3, -2), ForgeData.TRAIL_R * .55, CRUST.lerp(HOT, k))
	var a := at(f.anvil)
	draw_circle(a + Vector2(8, 11), 1.25 * S, Color(0, 0, 0, .35))
	draw_circle(a, 1.25 * S, Color("#4a3322"))
	draw_colored_polygon(PackedVector2Array([a + Vector2(-1.5, 0) * S, a + Vector2(-.7, -.5) * S, a + Vector2(1.0, -.5) * S, a + Vector2(1.0, .5) * S, a + Vector2(-.7, .5) * S]), IRON_D)
	draw_colored_polygon(PackedVector2Array([a + Vector2(-1.35, 0) * S, a + Vector2(-.65, -.38) * S, a + Vector2(.9, -.38) * S, a + Vector2(.9, .38) * S, a + Vector2(-.65, .38) * S]), IRON)


## The Forgemother herself, from above (called by Enemy._draw): iron plates that glow with her heat, and her hammer.
static func draw_mother(e: Enemy) -> void:
	var m: Dictionary = w.mother
	var R := e.r * 1.35  # (her plates and arms reach past the circle that is struck)
	var k: float = clampf(m.heat / ForgeData.HEAT_HOT, 0, 1)
	if m.hot: k = lerpf(.55, 1.0, clampf(m.heat / ForgeData.HEAT_HOT, 0, 1))
	var plate := glow(k * .85) if m.crack <= 0 else Color("#8b95a3")
	var face := (Run.P.position - e.position).angle()
	e.draw_circle(Vector2(6, 9), R * 1.15, Color(0, 0, 0, .4))
	e.draw_set_transform(Vector2.ZERO, face)
	# the hammer in her right hand, drawn back a little as a blow comes
	var back: float = clampf(1.0 - e.cd, 0, 1) * .5
	e.draw_set_transform(Vector2.ZERO, face - back)
	e.draw_line(Vector2(R * .2, R * 1.0), Vector2(R * 1.55, R * .75), Color("#4a3322"), 8, true)
	e.draw_rect(Rect2(R * 1.35, R * .35, R * .6, R * .85), Color("#25242a"))
	e.draw_rect(Rect2(R * 1.42, R * .42, R * .46, R * .71), glow(k * .6))
	e.draw_set_transform(Vector2.ZERO, face)
	# arms, shoulders, the breastplate's ribs, her head
	for sd in [-1.0, 1.0]:
		e.draw_circle(Vector2(R * .3, sd * R * .95), R * .34, Color("#1c1a1e"))
		e.draw_circle(Vector2(R * .3, sd * R * .95), R * .27, plate.darkened(.15))
		e.draw_circle(Vector2(-R * .05, sd * R * .72), R * .52, Color("#1c1a1e"))
		e.draw_circle(Vector2(-R * .05, sd * R * .72), R * .45, plate)
	e.draw_circle(Vector2(-R * .1, 0), R * .8, Color("#1c1a1e"))
	e.draw_circle(Vector2(-R * .1, 0), R * .72, plate.darkened(.08))
	for q in 3: e.draw_arc(Vector2(-R * .1, 0), R * (.32 + .15 * q), PI * .62, PI * 1.38, 16, plate.darkened(.4), 3, true)
	e.draw_circle(Vector2(R * .12, 0), R * .38, Color("#1c1a1e"))
	e.draw_circle(Vector2(R * .12, 0), R * .31, Color("#4a2c22"))
	for sd in [-1.0, 1.0]: e.draw_circle(Vector2(R * .34, sd * R * .12), 3, HOT if k > .1 else Color("#c8641e"))
	if m.crack > 0:
		for q in 6:
			var a := q * TAU / 6 + .4
			var p := Vector2.from_angle(a) * R * .25
			e.draw_polyline(PackedVector2Array([p, p + Vector2.from_angle(a + .5) * R * .3, p + Vector2.from_angle(a - .2) * R * .75]), Color("#ff9a3a"), 3, true)
	e.draw_set_transform(Vector2.ZERO)
	# how hot she is, round her
	e.draw_arc(Vector2.ZERO, R * 1.55, -PI / 2, -PI / 2 + TAU * minf(1, m.heat / ForgeData.HEAT_MAX), 48, Color(glow(maxf(.45, k)), .8), 4, true)
	if m.quench > 0: e.draw_arc(Vector2.ZERO, R * 1.75, -PI / 2, -PI / 2 + TAU * minf(1, m.quench / ForgeData.QUENCH), 48, Color("#9fd8ff", .9), 3, true)


## Bellows: a leather wedge lying by the channel, its nozzle to the metal; it breathes while it blows.
func _draw_bellows(f: Dictionary, i: int) -> void:
	var S := ForgeData.T
	var c := at(f.bellows[i].at)
	var b: Dictionary = w.bellows[i]
	var br: float = .5 + .5 * sin(Run.time * 7) if b.t > 0 else .15
	var half := S * (.62 + .22 * br)
	var top := c + Vector2(0, -.75 * S)
	draw_colored_polygon(PackedVector2Array([top + Vector2(6, 8), c + Vector2(half + 6, .85 * S + 8), c + Vector2(-half + 6, .85 * S + 8)]), Color(0, 0, 0, .35))
	draw_line(top, top + Vector2(0, -.45 * S), IRON, 11)
	draw_colored_polygon(PackedVector2Array([top + Vector2(-8, 0), top + Vector2(8, 0), c + Vector2(half, .8 * S), c + Vector2(-half, .8 * S)]), Color("#6b4129"))
	for q in 4:
		var u := (q + 1) / 5.0
		draw_line(top.lerp(c + Vector2(-half, .8 * S), u), top.lerp(c + Vector2(half, .8 * S), u), Color("#40261a"), 3)
	draw_line(c + Vector2(-half - 4, .8 * S), c + Vector2(half + 4, .8 * S), Color("#8a5a38"), 9)
	draw_line(c + Vector2(0, .8 * S), c + Vector2(0, (1.05 + .2 * br) * S), Color("#8a5a38"), 7)
	if b.t > 0:
		for q in 4:
			var u := fmod(Run.time * 2.2 + q * .25, 1.0)
			var o := Vector2((q - 1.5) * 7 * (1 + u), -S * (.5 + 1.1 * u))
			draw_line(top + o, top + o + Vector2(0, -12), Color(1, 1, 1, .5 * (1 - u)), 2, true)
		draw_arc(c + Vector2(0, .1 * S), 1.15 * S, -PI / 2, -PI / 2 + TAU * b.t / ForgeData.BLOW, 40, Color("#e8fff4", .5), 3, true)


func _furnace(f: Dictionary) -> void:
	var S := ForgeData.T
	var c := at(f.furnace.at)
	var R: float = f.furnace.r * S
	var hot := 1.0 if not w.pour.is_empty() else clampf(1.0 - w.next / ForgeData.IDLE, .15, .8)
	if w.pour.is_empty() and w.next < ForgeData.WARN: hot = .7 + .3 * sin(Run.time * 22)
	draw_circle(c + Vector2(12, 15), R, Color(0, 0, 0, .4))
	draw_circle(c, R, Color("#3a2e2a"))
	for q in 12: draw_line(c + Vector2.from_angle(q * TAU / 12) * R * .72, c + Vector2.from_angle(q * TAU / 12) * R, Color("#241b18"), 4)
	draw_circle(c, R * .7, IRON_D)
	draw_circle(c, R * .58, Color("#7a200c").lerp(HOT, hot))
	draw_circle(c, R * .3, Color("#c23a14").lerp(Color("#fff0c0"), hot))
	var l := at(f.furnace.lever)
	var down: bool = not w.pour.is_empty() or w.next <= ForgeData.WARN
	draw_circle(l, .3 * S, IRON_D)
	draw_line(l, l + Vector2(0, 26) .rotated(-.9 if down else .9), IRON.lightened(.2), 7)
	draw_circle(l + Vector2(0, 26).rotated(-.9 if down else .9), 7, Color("#c0503a"))


func _gate(n: int, f: Dictionary, i: int) -> void:
	var S := ForgeData.T
	var g: Dictionary = f.gates[i]
	var c := at(g.at)
	draw_circle(c, .95 * S, IRON_D)
	draw_circle(c, .8 * S, IRON)
	# open toward the channel it sends the pour down
	var pts: Array = f.channels[int(g.outs[gate_out(n, i)])].pts
	var d := (Vector2(pts[1][0], pts[1][1]) - Vector2(pts[0][0], pts[0][1])).normalized()
	draw_line(c, c + d * .95 * S, CRUST, 20)
	draw_circle(c, 13, CRUST)
	var tip := c + d * .72 * S
	draw_colored_polygon(PackedVector2Array([tip + d * 12, tip - d * 8 + d.orthogonal() * 13, tip - d * 8 - d.orthogonal() * 13]), Color("#ffd27a"))


func _draw_lift(n: int, f: Dictionary, k: String) -> void:
	var S := ForgeData.T
	var c := at(f[k].at)
	var free := way_free(n, k)
	draw_circle(c, 2.1 * S, CRUST)
	draw_circle(c, 1.85 * S, Color("#5a4632") if free else Color("#3a302a"))
	for q in range(-3, 4): draw_line(c + Vector2(q * .5, -sqrt(maxf(0, 3.2 - q * q * .25))) * S, c + Vector2(q * .5, sqrt(maxf(0, 3.2 - q * q * .25))) * S, Color("#2e231c"), 3)
	draw_arc(c, 1.85 * S, 0, TAU, 48, IRON if free else IRON_D, 8, true)
	for q in 4: draw_circle(c + Vector2.from_angle(PI / 4 + q * PI / 2) * 1.85 * S, 9, IRON.lightened(.15))
	if not free:
		draw_line(c + Vector2(-1.2, -1.2) * S, c + Vector2(1.2, 1.2) * S, IRON, 9)
		draw_line(c + Vector2(1.2, -1.2) * S, c + Vector2(-1.2, 1.2) * S, IRON, 9)
	if w.ride > 0 and Run.P.position.distance_to(c) < 1.7 * S: draw_arc(c, 1.5 * S, -PI / 2, -PI / 2 + TAU * w.ride / ForgeData.RIDE, 40, Color("#ffd27a"), 5, true)


## What stands over people: the hammers' heads, and the rock that hides a secret room.
class Over extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone: return
		var f := Forge.F(Forge.num(Run.zone))
		var S := ForgeData.T
		for i in f.get("feeds", []).size(): _rock(f.feeds[i], Forge.fed(Forge.num(Run.zone), i))
		for h in f.get("hammers", []):
			var b := Forge.beat(h)
			# falls in the last tenth of the beat, lifts again slowly
			var up: float = (1.0 - b) / .06 if b > .94 else minf(1.0, b / .35)
			var c := Forge.at(h.at) + Vector2(0, -h.h * S * .5 - 10)
			var head := Vector2(h.w - .5, 1.6) * S
			# seen from above: its beam reaches out over the plate as it falls
			var reach: float = lerpf(h.h * S - 30, 20.0, clampf(up, 0, 1))
			draw_rect(Rect2(c + Vector2(-9, 0), Vector2(18, reach)), Color("#4a3626"))
			draw_rect(Rect2(c + Vector2(-head.x / 2 + 8, reach - head.y + 12), head), Color(0, 0, 0, .35))
			draw_rect(Rect2(c + Vector2(-head.x / 2, reach - head.y), head), Forge.IRON_D)
			draw_rect(Rect2(c + Vector2(-head.x / 2, reach - head.y), head).grow(-5), Forge.IRON)


	## Solid rock over the room, with no more than a hair of a seam where the door is; it fades as the door slides aside.
	func _rock(fe: Dictionary, open: bool) -> void:
		var k: float = clampf(Forge.w.opening / ForgeData.OPENING, 0, 1) if open else 1.0
		if k <= 0: return
		var b := Forge.box(fe.room)
		draw_rect(b, Color(Forge.WALL, k))
		draw_rect(b.grow(-5), Color(Forge.WALL_TOP, k))
		var d := Forge.box(fe.door)
		if open: d.position.x += d.size.x * (1 - k)
		for x in [d.position.x, d.end.x]: draw_line(Vector2(x, d.position.y + 8), Vector2(x, d.end.y - 5), Color(Forge.WALL, k * .8), 2)


## The darkness: black but for what glows. Each light is a stretch of something hot (or a point), brighter near it.
class Dark extends ColorRect:
	const MAX := 40
	const SHADER := "shader_type canvas_item;
uniform vec4 seg[40]; uniform vec2 lit[40]; uniform int count = 0; uniform vec2 box; uniform float dark = .72;
void fragment() {
	vec2 p = UV * box; float l = 0.; float warm = 0.;
	for (int i = 0; i < count; i++) {
		vec2 a = seg[i].xy, d = seg[i].zw - a;
		float t = clamp(dot(p - a, d) / max(dot(d, d), 1.), 0., 1.);
		float k = (1. - smoothstep(.25, 1., distance(p, a + d * t) / lit[i].x)) * abs(lit[i].y);
		l = 1. - (1. - l) * (1. - k);
		if (lit[i].y > 0.) warm = max(warm, k);
	}
	float a = dark * (1. - l);
	COLOR = vec4(mix(vec3(.01, .005, .01), vec3(1., .42, .1), warm * .5), max(a, warm * .13));
}"

	func _ready() -> void:
		size = (get_parent() as Zone).size
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SHADER
		m.set_shader_parameter("box", size)
		m.set_shader_parameter("dark", Forge.F(Forge.num(get_parent())).get("dark", .72))
		material = m

	## [[a, b, reach, strength]]: strength below 0 is a plain light, without the metal's warmth (yours).
	func lights() -> Array:
		var f := Forge.F(Forge.num(Run.zone))
		var S := ForgeData.T
		var out := [[Run.P.position, Run.P.position, 330.0, -1.0]]
		var fu := Forge.at(f.furnace.at)
		out.append([fu, fu, 9.0 * S, .9 if not Forge.w.pour.is_empty() else .6])
		if f.has("river"):
			var r := Forge.box(f.river)
			out.append([Vector2(r.get_center().x, r.position.y), Vector2(r.get_center().x, r.end.y), 9.5 * S, .85])
		for s in Forge.running(): out.append([s[0], s[1], 6.5 * S, .95])
		for c in Forge.w.cooling:
			for s in Forge.pieces(f.channels[c.ch].pts, c.d): out.append([s[0], s[1], 6.0 * S, .8 * c.t / ForgeData.COOL])
		for s in Forge.spills(): out.append([s[0], s[0], 6.5 * S, .9])
		for i in f.get("feeds", []).size():
			if Forge.fed(Forge.num(Run.zone), i):
				out.append([Forge.at(f.feeds[i].at), Forge.at(f.feeds[i].at), 6.0 * S, .7])
				var rc := Forge.box(f.feeds[i].room).get_center()
				out.append([rc, rc, 5.0 * S, .5])
		var mo: Dictionary = Forge.w.mother
		if mo.has("e") and is_instance_valid(mo.e) and mo.e.hp > 0: out.append([mo.e.position, mo.e.position, 6.0 * S, .35 + .55 * minf(1, mo.heat / ForgeData.HEAT_HOT)])
		if f.has("out") and Forge.way_free(Forge.num(Run.zone), "out"): out.append([Forge.at(f.out.at), Forge.at(f.out.at), 7.0 * S, -.8])
		for t in Forge.w.trail.slice(-6): out.append([t.p, t.p, 3.0 * S, .7 * t.t / ForgeData.TRAIL_SECS])
		# a secret's glint shows in the dark, too
		if Forge.w.whisper > ForgeData.WHISPER - 1.0:
			for i in f.get("breaks", []).size():
				if not Forge.mended(Forge.num(Run.zone), i): out.append([Forge.at(f.breaks[i].at), Forge.at(f.breaks[i].at), 3.0 * S, -.45 * sin(PI * (ForgeData.WHISPER - Forge.w.whisper))])
		for m in Forge.w.moulds + Forge.w.plugs:
			var k: float = clampf(m.c / m.need, 0, 1)
			if m.e != null and k > .05: out.append([m.e.position, m.e.position, 6.0 * S, k * .85])
		if f.has("waystone") and Forge._d().woken.has(Run.zone.id): out.append([Forge.at(f.waystone), Forge.at(f.waystone), 4.0 * S, -.7])
		for p in Run.PR:
			if p.el in ["fire", "lightning"]: out.append([Vector2(p.x, p.y), Vector2(p.x, p.y), 3.5 * S, .6])
		return out.slice(0, MAX)

	func _process(_dt: float) -> void:
		if get_parent() != Run.zone or Run.P == null or Forge.w.get("furnace") == null: return
		var segs := PackedVector4Array()
		var lit := PackedVector2Array()
		for l in lights():
			segs.append(Vector4(l[0].x, l[0].y, l[1].x, l[1].y))
			lit.append(Vector2(l[2], l[3]))
		var n := segs.size()
		segs.resize(MAX)
		lit.resize(MAX)
		var m: ShaderMaterial = material
		m.set_shader_parameter("seg", segs)
		m.set_shader_parameter("lit", lit)
		m.set_shader_parameter("count", n)


## The words over the floor's pieces, in the light.
class Words extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Run.quiet or Run.P == null: return
		var n := Forge.num(Run.zone)
		var f := Forge.F(n)
		var key := {"key": Controls.prompt("interact")}
		if Run.talk_to.begins_with("sluice:"): _say(tr(ForgeData.SLUICE).format(key), Forge.at(f.gates[int(Run.talk_to.substr(7))].at) + Vector2(0, -56), Color("#ffd76a"))
		elif Run.talk_to.begins_with("bellows:"): _say(tr(ForgeData.BELLOWS).format(key), Forge.at(f.bellows[int(Run.talk_to.substr(8))].at) + Vector2(0, 86), Color("#ffd76a"))
		elif Run.talk_to == "lever": _say(tr(ForgeData.LEVER).format(key), Forge.at(f.furnace.lever) + Vector2(0, -44), Color("#ffd76a"))
		for k in ["down", "up", "out"]:
			if f.has(k) and Forge.way_free(n, k) and Run.P.position.distance_to(Forge.at(f[k].at)) < 3.5 * ForgeData.T:
				_say(tr({"down": ForgeData.LIFT_DOWN, "up": ForgeData.LIFT_UP, "out": ForgeData.LIFT_OUT}[k]), Forge.at(f[k].at) + Vector2(0, -2.5 * ForgeData.T), Color("#ffd9a8"))

	func _say(s: String, p: Vector2, c: Color) -> void: Look.wtext(self, Look.BODY, 14, s, p, c)

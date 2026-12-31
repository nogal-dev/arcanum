class_name Artifacts
## What hangs from your belt (v0.120; what each does and says, in ArtifactData). Save.d.artifacts: have, in the order you found them;
## worn: those on a hook.

static var _next := 0.0          # when the canary sings again (Run.time)
static var _slow := 0.0          # what is left of its half second
static var sang := -9.0          # when it last sang, and when a spell last went out on the beat
static var on_beat := -9.0
static var _beats := -1
## What they are doing, as it is seen (ArtifactFX): {k, t, life, ...}.
static var acts := []
static func _act(k: String, life: float, more := {}) -> void:
	var q := {"k": k, "t": Run.time, "life": life}
	q.merge(more, true)
	acts.append(q)
static func acting(k: String) -> bool: return acts.any(func(q): return q.k == k)
## The one you have just got, held up for a moment: {id, t}.
static var shown := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _d() -> Dictionary:
	if not Save.d.get("artifacts") is Dictionary: Save.d.artifacts = {"have": [], "worn": []}
	return Save.d.artifacts
static func has(id: String) -> bool: return Save.d.get("artifacts") is Dictionary and Save.d.artifacts.have.has(id)
static func any() -> bool: return Save.d.get("artifacts") is Dictionary and not Save.d.artifacts.have.is_empty()
static func worn(id: String) -> bool: return Save.d.get("artifacts") is Dictionary and Save.d.artifacts.worn.has(id)


## How many hooks your belt has: one, until somebody gives you a better one (v0.129).
static func hooks() -> int: return int(Save.d.artifacts.get("hooks", ArtifactData.HOOKS)) if Save.d.get("artifacts") is Dictionary else ArtifactData.HOOKS


## It is yours, and it hangs from your belt if there is a hook free.
static func give(id: String) -> void:
	if has(id): return
	var d := _d()
	d.have.append(id)
	var free: bool = d.worn.size() < hooks() and not (ArtifactData.USED.has(id) and d.worn.any(func(o): return ArtifactData.USED.has(o)))
	if free: d.worn.append(id)
	shown = {"id": id, "t": 0.0}
	Sound.play("learn")
	Run.toast(T(ArtifactData.FOUND if free else ArtifactData.KEPT).format({"name": T(ArtifactData.ITEMS[id].name)}), Color(ArtifactData.ITEMS[id].c))
	Save.save()


## On a hook, in the place of the last one if there is none free; or off it.
static func hang(id: String, on := true) -> void:
	var d := _d()
	if not has(id) or Run.fight > 0: return
	d.worn.erase(id)
	if on:
		# (one key, so one of those that are used)
		if ArtifactData.USED.has(id): d.worn = d.worn.filter(func(o): return not ArtifactData.USED.has(o))
		while d.worn.size() >= hooks(): d.worn.pop_back()
		d.worn.append(id)


# ---------------------------------------------------------------- each frame (GameWorld)

static func reset() -> void:
	_slow = 0.0
	_next = 0.0
	cold_at = -99.0
	burning = false
	full = 0.0
	looking = {}
	planted = {}
	branded = null
	tied = 0.0
	acts = []
	anchor = {}
	_warm = -9.0
	winged = {}
	_lower()
	sang = -9.0
	on_beat = -9.0
	shown = {}
	Engine.time_scale = 1.0


static func update(dt: float) -> void:
	if not shown.is_empty():
		shown.t += dt
		if shown.t > 4.5: shown = {}
	if burning and not worn("blind"): burning = false
	if not looking.is_empty(): _looks(dt)
	if not planted.is_empty(): _keeps(dt)
	if branded != null: _burns(dt)
	if tied > 0:
		tied = maxf(0, tied - dt)
		if tied <= 0: _act("loose", .3, {"all": Run.PR.map(func(p): return [Vector2(p.x, p.y), float(p.r)])})
	acts = acts.filter(func(q): return Run.time - q.t < q.life)
	_anchored(dt)
	if worn("soles"): _treads()
	if not winged.is_empty(): _beats_wings(dt)
	if worn("heartbeat"): _beat()
	if worn("canary") and Run.time >= _next and Run.P.hp > 0 and unseen_blow(): _sing()


## In real time, whatever else is going on: nobody is left in slow motion by a talk or a menu.
static func real(dt: float) -> void:
	if _slow <= 0: return
	_slow = 0.0 if Run.mode != "play" else _slow - dt
	Engine.time_scale = ArtifactData.SLOW if _slow > 0 else 1.0


static func _sing() -> void:
	_next = Run.time + ArtifactData.QUIET
	_slow = ArtifactData.SLOW_FOR
	sang = Run.time
	Engine.time_scale = ArtifactData.SLOW
	Sound.play("canary")


## Behind you, or off the screen.
static func hidden(p: Vector2) -> bool:
	var P := Run.P
	var to := p - P.position
	if to.length() < 6: return false
	if absf(to.angle_to(P.aim - P.position)) > ArtifactData.SEES: return true
	return P.is_inside_tree() and not (P.get_viewport().get_canvas_transform().affine_inverse() * P.get_viewport_rect()).has_point(p)


## Is something about to land on you from where you aren't looking?
static func unseen_blow() -> bool:
	var P := Run.P
	if P.iframes > 0: return false
	for o in Run.PR:
		if o.get("team", "player") != "enemy": continue
		var v := Vector2(o.vx, o.vy)
		var to := P.position - Vector2(o.x, o.y)
		if v.length() < 1 or to.length() > v.length() * ArtifactData.SOON + P.r + 14: continue
		# (toward you, and not past you)
		if v.normalized().dot(to.normalized()) > .3 and absf(v.normalized().cross(to)) < P.r + float(o.get("r", 8)) + 6 and hidden(Vector2(o.x, o.y)): return true
	for t in Run.TE:
		if t.t > ArtifactData.SOON or t.t <= 0: continue
		var from := Vector2(t.x, t.y)
		if t.kind == "line":
			if hidden(from) and Hits.you_along(t.x, t.y, t.x2, t.y2, t.w) >= 0: return true
		elif P.position.distance_to(from) < t.r + P.r and (t.get("hazard", false) or hidden(from)): return true
	return false


# ---------------------------------------------------------------- the heartbeat

## Seconds from the nearest beat: below 0, before it.
static func off_beat() -> float:
	var k := fposmod(Run.time, ArtifactData.BEAT)
	return k if k < ArtifactData.BEAT / 2 else k - ArtifactData.BEAT
## How brightly it glows: up to the beat and down after it.
static func glow() -> float:
	var k := off_beat()
	return clampf(1 + k / .5, 0, 1) if k < 0 else clampf(1 - k / .7, 0, 1)


static func _beat() -> void:
	var n := floori(Run.time / ArtifactData.BEAT)
	if n == _beats: return
	# (not on the first frame it hangs there)
	if _beats == n - 1: Sound.play("heart", Run.P.position, -4 if Run.fight > 0 else -13, 1.25)
	_beats = n


## A spell going out now: does it go out on the beat, for nothing?
static func free_cast() -> bool:
	if not worn("heartbeat"): return false
	var k := off_beat()
	if k < -ArtifactData.EARLY or k > ArtifactData.LATE: return false
	on_beat = Run.time
	return true


## The frost heart: whoever has just hit you, if they are near enough to touch, freezes where they stand.
static var cold_at := -99.0
static func chill(from: Dictionary) -> void:
	if not worn("frostheart") or Run.time - cold_at < ArtifactData.COLD_AGAIN: return
	var P := Run.P
	var by: Enemy = null
	for e: Enemy in Run.enemies_near(P.x, P.y, ArtifactData.NEAR):
		if e.trouble != "" or e.hp <= 0 or String(from.get("who", e.def.id)) != e.def.id: continue
		if by == null or e.position.distance_to(P.position) < by.position.distance_to(P.position): by = e
	if by == null: return
	cold_at = Run.time
	Combat.freeze_e(by, ArtifactData.CHILLS)
	_act("ice", 3.0, {"e": by, "p": by.position, "r": by.r, "by": P.position, "a": by.position.angle_to_point(P.position)})
	Sound.play("hit_frost", by.position, 0, 1.3)


## Halla's rope: your last breath, and it pulls you out of there. True if it did.
static func pull() -> bool:
	if not worn("rope") or _d().get("spent", false): return false
	_d().spent = true
	var P := Run.P
	P.hp = P.max * ArtifactData.THREAD
	P.iframes = ArtifactData.SAFE_FOR
	# away from whoever is nearest, to somewhere you can stand
	var foe := Run.nearest_enemy(P.x, P.y, 600, [])
	var away := (P.position - foe.position).angle() if foe != null else 0.0
	for a: float in [0.0, .5, -.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]:
		var u := Vector2.from_angle(away + a)
		var clear := range(1, 9).all(func(i): return not Run.zone.bad_step(P.position + u * ArtifactData.PULL * i / 8.0, P.r))
		if not clear or Tide.deep(Run.zone, P.position + u * ArtifactData.PULL): continue
		if Heights.has(Run.zone) and absf(Heights.level(Run.zone, P.position) - Heights.level(Run.zone, P.position + u * ArtifactData.PULL)) > .3: continue
		var to: Vector2 = P.position + u * ArtifactData.PULL
		var d := ArtifactData.ROPE
		_act("rope", d.waist + .4, {"from": P.position, "to": to, "bite": to + u * 52})
		P.hop = {"from": P.position, "to": to, "t": -d.goes / (d.there - d.goes), "long": d.there - d.goes, "h": Storeys.height(P), "hauled": true}
		break
	P.kx = 0
	P.ky = 0
	Run.txt(P.x, P.y - 34, T(ArtifactData.PULLS), "#ffe9b0", true, 1.6)
	Sound.play("creak", P.position, 2, 1.7)
	Run.shake = maxf(Run.shake, .3)
	return true
static func rest() -> void:
	if not has("rope") or not _d().get("spent", false): return
	_d().spent = false
	_act("coil", 1.5)
	Run.toast(T(ArtifactData.TIED_AGAIN), Color("#d8c59a"))


# ---------------------------------------------------------------- those you use (the "belt" key)

static var burning := false      # the blind lantern
static var looking := {}         # through the glass: {t, to, p}
static func dark() -> bool: return burning and worn("blind")


static func use() -> void:
	if worn("spy"): return _spy()
	if worn("blind"):
		burning = not burning
		Sound.play("fizzle" if burning else "spark", Run.P.position, -4)
		Run.toast(T(ArtifactData.LIT if burning else ArtifactData.UNLIT), Color("#b8a8e0"))
		if burning: Hearth.go_out(ArtifactData.DARK_OUT)
	elif worn("glass"): _look()
	elif worn("handbell"): _toll()
	elif worn("stake"): _plant()
	elif worn("iron"): _brand()
	elif worn("knot"): _tie()
	elif worn("feather"): _raise()


## The hand bell (v0.128): your spells fill it, and the last one gives it its colour.
static var full := 0.0
static var tint := ""
static var _drop := -9.0
static var tolled := {"t": -9.0, "p": Vector2.ZERO}
static func struck(e: Enemy, el: String) -> void:
	if e.has_meta("dazed"): e.remove_meta("dazed")
	var fills: String = "handbell" if worn("handbell") else "stake" if worn("stake") else "iron" if worn("iron") else "knot" if worn("knot") else "feather" if worn("feather") else ""
	if fills == "" or Run.time - _drop < ArtifactData.BELL_EVERY: return
	_drop = Run.time
	if el != "": tint = el
	var was := full
	full = minf(1, full + 1.0 / ArtifactData.BELL_HITS)
	if full > .999: full = 1.0
	if full >= 1 and was < 1:
		if fills == "handbell": Sound.play("bell", Run.P.position, -14, 2.4)
		else: Sound.play("learn", Run.P.position, -14, 1.6)
		Run.toast(T({"handbell": ArtifactData.BELL_FULL, "stake": ArtifactData.STAKE_FULL, "iron": ArtifactData.IRON_FULL, "knot": ArtifactData.KNOT_FULL, "feather": ArtifactData.FEATHER_FULL}[fills]), Color("#e8c878"))


static func _toll() -> void:
	if full < 1: return Run.toast(T(ArtifactData.BELL_EMPTY), Color("#c99a66"))
	full = 0.0
	var P := Run.P
	tolled = {"t": Run.time, "p": P.position}
	_act("toll", .85, {"p": P.position, "el": tint, "R": ArtifactData.BELL_FAR})
	Sound.play("bell", P.position, 0, 2.0)
	for e: Enemy in Run.enemies_near(P.x, P.y, ArtifactData.BELL_FAR):
		if e.trouble != "" or e.hp <= 0 or e.yielded != "" or e.def.has("person") and Bandits.is_friend(e) or not Storeys.together(e, P): continue
		# what it was about to do, it doesn't
		Run.TE = Run.TE.filter(func(t): return t.get("who", "") != e.def.id or Vector2(t.x, t.y).distance_to(e.position) > 70)
		e.cd = maxf(e.cd, .8)
		if e.def.id == "archivist": e.stun = maxf(e.stun, ArtifactData.BELL_LOST)      # (he used to be called with it)
		elif e.tier == "boss": Combat.stun_e(e, ArtifactData.BELL_LOST)
		else:
			e.set_meta("dazed", Run.time + ArtifactData.BELL_LOST * Combat.control(e, "stun"))
			e.set_meta("dazed_a", randf() * TAU)


## (Creatures) It turns about, looking for you where you aren't.
static func dazed(e: Enemy, dt: float, zone: Zone) -> bool:
	if Run.time > float(e.get_meta("dazed")):
		e.remove_meta("dazed")
		return false
	e.aggro = false
	var a: float = float(e.get_meta("dazed_a")) + sin(Run.time * 2.3 + e.get_instance_id() % 7) * 1.4
	e.rotation_face = lerp_angle(e.rotation_face, a, minf(1, dt * 5))
	e.move(dt, Vector2.from_angle(a) * e.sp * .3 * Combat.speed_factor(e, true), zone)
	return true


## The boundary stake (v0.137): driven in where you stand, no creature crosses the line round it for a while. What they throw does.
static var planted := {}         # {p, t, zone}
static func _plant() -> void:
	if full < 1: return Run.toast(T(ArtifactData.STAKE_EMPTY), Color("#c99a66"))
	full = 0.0
	planted = {"p": Run.P.position, "t": ArtifactData.STAKE_FOR, "zone": Run.zone, "at": Run.time}
	Sound.play("hit_earth", Run.P.position, 0, 1.2)


static func _keeps(dt: float) -> void:
	planted.t -= dt
	if planted.t <= 0 or not is_same(planted.zone, Run.zone):
		planted = {}
		return
	var p: Vector2 = planted.p
	for e: Enemy in Run.enemies_near(p.x, p.y, ArtifactData.STAKE_R + 60):
		if e.trouble != "" or e.hp <= 0 or e.tier == "boss" or e.yielded != "": continue
		var d := e.position.distance_to(p)
		var out: float = ArtifactData.STAKE_R + e.r
		if d >= out: continue
		var u := (e.position - p) / d if d > 1 else Vector2.RIGHT
		# (over the line, back to it at once; whoever was inside when you drove it in, pushed out)
		var to: Vector2 = p + u * minf(out, d + ArtifactData.STAKE_PUSH * dt)
		if not Run.zone.bad_step(to, e.r): e.position = to
		if (Vector2(e.kx, e.ky)).dot(u) < 0:
			e.kx = 0
			e.ky = 0


## The branding iron (v0.137): the others take whoever wears the mark for one of yours, and it them. Their blows hurt each other little, and don't kill.
static var branded: Enemy = null
static var _brand_t := 0.0
static func _brand() -> void:
	if full < 1: return Run.toast(T(ArtifactData.IRON_EMPTY), Color("#c99a66"))
	var P := Run.P
	var best: Enemy = null
	for e: Enemy in Run.enemies_near(P.x, P.y, ArtifactData.IRON_REACH):
		if e.trouble != "" or e.hp <= 0 or e.tier == "boss" or e.yielded != "" or not Storeys.together(e, P): continue
		if best == null or e.position.distance_to(P.aim) < best.position.distance_to(P.aim): best = e
	if best == null: return Run.toast(T(ArtifactData.IRON_NOBODY), Color("#c99a66"))
	full = 0.0
	branded = best
	_brand_t = ArtifactData.IRON_FOR
	Run.line(P.x, P.y, best.x, best.y, Color("#ff7a3a"), 4)
	Run.ring(best.x, best.y, best.r + 16, Color("#ff7a3a"), .5)
	Sound.play("hit_fire", best.position, 0, 1.4)


static func _burns(dt: float) -> void:
	_brand_t -= dt
	var gone: bool = _brand_t <= 0 or not is_instance_valid(branded) or branded.hp <= 0 or not Run.E.has(branded)
	var first: Enemy = null
	for e: Enemy in Run.E:
		if e.trouble != "" or e.yielded != "" or e == branded: continue
		if gone or e.tier == "boss" or e.position.distance_to(branded.position) > ArtifactData.IRON_FAR:
			if e.has_meta("branded"):
				e.remove_meta("branded")
				e.after = null
			continue
		if first == null or e.position.distance_to(branded.position) < first.position.distance_to(branded.position): first = e
		if e.after != null: continue
		e.after = branded
		e.aggro = true
		e.set_meta("branded", true)
	if gone:
		if is_instance_valid(branded): branded.after = null
		branded = null
		return
	branded.after = first


## (Creatures, Spells) What one of them throws at another.
static func brand_land(t: Dictionary) -> void:
	if not is_instance_valid(branded): return
	for e: Enemy in Run.E:
		if e != branded and e != branded.after or e.hp <= 0 or String(t.get("who", "")) == e.def.id and Vector2(t.x, t.y).distance_to(e.position) < e.r + 4: continue
		var hit: bool = Hits.along(e, t.x, t.y, t.x2, t.y2, t.w) >= 0 if t.kind == "line" else Hits.touch(e, t.x, t.y, t.r) if t.kind == "ring" else e.position.distance_to(Vector2(t.x2, t.y2)) < e.r + 34
		if hit: _feebly(e, t.dmg)
static func brand_bolt(p: Dictionary) -> bool:
	if not is_instance_valid(branded): return false
	for e in [branded, branded.after]:
		if e == null or not is_instance_valid(e) or e.hp <= 0 or String(p.get("who", "")) == e.def.id and p.get("age", 1.0) < .15: continue
		# (not its own, as it leaves)
		if Vector2(p.vx, p.vy).dot(e.position - Vector2(p.x, p.y)) <= 0 or not Hits.touch(e, p.x, p.y, p.r + 4): continue
		_feebly(e, p.dmg)
		return true
	return false
static func _feebly(e: Enemy, dmg: float) -> void:
	if e.hp <= 1: return
	e.hp = maxf(1, e.hp - dmg * ArtifactData.IRON_DMG)
	Run.txt(e.x, e.y - e.r - 10, str(roundi(dmg * ArtifactData.IRON_DMG)), Color("#c9b9a4"))


## The knot (v0.145): all that has been thrown and is in the air, yours and theirs, stays where it is for a while. You don't, and neither do they.
static var tied := 0.0
static func still() -> bool: return tied > 0
static func _tie() -> void:
	if full < 1: return Run.toast(T(ArtifactData.KNOT_EMPTY), Color("#c99a66"))
	full = 0.0
	tied = ArtifactData.KNOT_FOR
	Sound.play("creak", Run.P.position, 2, 1.4)


## The gale feather (v0.147): she comes, the young one or, if you never won her over, her mother's shadow; and her wings lift them.
static var winged := {}         # {t, next, beat: when the last one was, n}
static func _raise() -> void:
	if full < 1: return Run.toast(T(ArtifactData.FEATHER_EMPTY), Color("#c99a66"))
	full = 0.0
	winged = {"t": ArtifactData.WINGS_FOR, "next": .35, "beat": -9.0, "n": 0}
	Sound.play("gust_warn", Run.P.position, 2, 1.5)


static func _beats_wings(dt: float) -> void:
	winged.t -= dt
	winged.next -= dt
	if winged.t <= 0:
		winged = {}
		return
	var P := Run.P
	var D := ArtifactData
	var beat: bool = winged.next <= 0
	if beat:
		winged.next += D.WINGS_EVERY
		winged.beat = Run.time
		winged.n += 1
		Sound.play("gust", P.position, -5, 1.5)
	for e: Enemy in Run.enemies_near(P.x, P.y, D.WINGS_FAR):
		if e.trouble != "" or e.hp <= 0 or e.yielded != "" or e.tier == "boss" or e.def.has("person") and Bandits.is_friend(e) or not Storeys.together(e, P): continue
		if beat:
			# what it was about to do, it doesn't
			Run.TE = Run.TE.filter(func(t): return t.get("who", "") != e.def.id or Vector2(t.x, t.y).distance_to(e.position) > 70)
			e.cd = maxf(e.cd, .5)
			e.set_meta("aloft", [Run.time, Run.time + D.WINGS_LIFT * Combat.control(e, "stun", .5)])
		if e.position.distance_to(P.position) < D.WINGS_NEAR + e.r and Run.time > float(e.get_meta("thrown", -9.0)) + 1.0:
			e.set_meta("thrown", Run.time)
			var u := P.position.direction_to(e.position) if e.position != P.position else Vector2.RIGHT
			Combat.shove(e, u.x * D.WINGS_THROW, u.y * D.WINGS_THROW)
			Run.ring(e.x, e.y, e.r + 16, Color("#eef6fb"), .35)


## (Creatures) In the air it can do nothing, but it goes wherever it is pushed.
static func aloft(e: Enemy, dt: float, zone: Zone) -> bool:
	if Run.time > float(e.get_meta("aloft")[1]):
		e.remove_meta("aloft")
		Run.ring(e.x, e.y, e.r + 8, Color(1, 1, 1, .5), .25)
		return false
	e.move(dt, Vector2.ZERO, zone)
	return true
## (Enemy) How far off the ground it is, 0 to 1.
static func lift(e: Enemy) -> float:
	if not e.has_meta("aloft"): return 0.0
	var a: Array = e.get_meta("aloft")
	return sin(PI * clampf((Run.time - a[0]) / maxf(.05, a[1] - a[0]), 0, 1)) * (a[2] if a.size() > 2 else 1.0)
## (Combat) A master near her only walks slower.
static func winds(e: Body) -> float:
	return ArtifactData.WINGS_SLOW if not winged.is_empty() and e is Enemy and e.tier == "boss" and e.position.distance_to(Run.P.position) < ArtifactData.WINGS_FAR else 1.0


## Osk's spyglass (v0.148): the view goes where you look, and you stay. {look, t, far, pane}
static var spying := {}
static func peered() -> Vector2: return spying.look if not spying.is_empty() else Vector2.ZERO
static func _spy() -> void:
	if not spying.is_empty(): return _lower()
	if _busy(): return Run.toast(T(ArtifactData.BUSY_SPY), Color("#c99a66"))
	var h := maxf(Heights.along(Run.zone, Run.P.position), 0.0)
	if h < ArtifactData.SPY_HIGH: return Run.toast(T(ArtifactData.SPY_LOW), Color("#c99a66"))
	if Peaks.in_cloud(Run.P.position): return Run.toast(T(ArtifactData.SPY_CLOUD), Color("#c99a66"))
	var pane := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://world/spyglass.gdshader")
	pane.material = m
	pane.set_anchors_preset(Control.PRESET_FULL_RECT)
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layer := CanvasLayer.new()
	layer.layer = 1
	layer.add_child(pane)
	Run.zone.add_child(layer)
	spying = {"look": Vector2.ZERO, "t": 0.0, "far": ArtifactData.SPY_FAR + ArtifactData.SPY_MORE * h, "pane": layer, "m": m}
	Sound.play("ui_click", Run.P.position, -4, 1.5)


static func _lower() -> void:
	if spying.is_empty(): return
	if is_instance_valid(spying.pane): spying.pane.queue_free()
	spying = {}


## (GameWorld) True while you look: your steps move the view.
static func peers(mv: Vector2, dt: float) -> bool:
	if spying.is_empty(): return false
	spying.t += dt
	var quit: bool = Run.fight > 0 or not worn("spy") or not is_instance_valid(spying.pane)
	if spying.t > .25: for k in ["dash", "interact", "cast_1"]: if Input.is_action_just_pressed(k): quit = true
	if quit:
		_lower()
		return false
	var at: Vector2 = Run.P.position + (spying.look + mv * ArtifactData.SPY_FAST * dt).limit_length(spying.far)
	at = at.clamp(Vector2(640, 360).min(Run.zone.size / 2), (Run.zone.size - Vector2(640, 360)).max(Run.zone.size / 2))
	spying.look = at - Run.P.position if mv != Vector2.ZERO or spying.look != Vector2.ZERO else Vector2.ZERO
	spying.m.set_shader_parameter("k", minf(1, spying.t * 5))
	return true


## (Hearth) A campfire of yours, under the sky.
static func remember(p: Vector2) -> void:
	if ArtifactData.SKY.has(Run.zone.id): _d().fire = {"zone": Run.zone.id, "x": p.x, "y": p.y}


static func _busy() -> bool: return Run.fight > 0 or Storm.busy() or Sight.night or Lamps.night() or Tide.aboard() or Sinking.out() or ReedNight.mode() != "" or Beacon.mode() != "" or Surge.mode() != "" or Flow.mode() != "" or Herd.mode() != "" or Favour.mode() != "" or Spill.mode() != "" or Run.zone.def.get("night", false) or Grip.busy() or not Run.P.hop.is_empty() or Run.P.storey != 0


static func _look() -> void:
	if not looking.is_empty(): return
	var d := _d()
	var why := ""
	var fire: Dictionary = d.get("fire", {})
	var back: Dictionary = d.get("back", {})
	var at: bool = not fire.is_empty() and fire.zone == Run.zone.id and Run.P.position.distance_to(Vector2(fire.x, fire.y)) < ArtifactData.AT_FIRE
	if not ArtifactData.SKY.has(Run.zone.id): why = ArtifactData.NO_SKY
	elif _busy(): why = ArtifactData.BUSY
	elif fire.is_empty(): why = ArtifactData.NO_FIRE
	elif at and back.is_empty(): why = ArtifactData.THERE
	if why != "": return Run.toast(T(why), Color("#c99a66"))
	looking = {"t": 0.0, "to": "back" if at else "fire", "p": Run.P.position}
	Sound.play("learn", Run.P.position, -8, 1.4)
	Run.toast(T(ArtifactData.LOOKING), Color("#a8dcd0"))


static func _looks(dt: float) -> void:
	looking.t += dt
	if _busy() or not worn("glass") or Run.P.position.distance_to(looking.p) > 26:
		looking = {}
		return
	if looking.t < ArtifactData.LOOKS: return
	var d := _d()
	var to: Dictionary = d[looking.to]
	var P := Run.P
	if looking.to == "fire": d.back = {"zone": Run.zone.id, "x": P.x, "y": P.y}
	else: d.back = {}
	var at := Vector2(to.x, to.y)
	var home: bool = looking.to == "fire"
	looking = {}
	(Run.zone.get_parent() as GameWorld).enter_zone(to.zone, at + (Vector2(0, 52) if home else Vector2.ZERO))
	Sound.play("whoosh", null, -4)
	Run.fade = 1.6
	Run.toast(T(ArtifactData.TO_FIRE if home else ArtifactData.TO_BACK), Color("#a8dcd0"))
	# (its embers were still there)
	if home: Hearth.conjure({"do": "campfire", "p": at})


## The plumb line (v0.192): what would push you or drag you doesn't. Its stone falls on the side the push comes from, holds you while it lasts and comes
## along if you walk. {s: how long it has been down, ends: when it began to rise, or -1, off: where from you, at, from: where it fell, last, trail}
static var anchor := {}
## (The night of La Calma's storm is another matter: there you are tied to a rope, and the wind is what it is about.)
static func steady() -> bool: return worn("plumb") and not Storm.roped()


## (Player) Something pushes you by this much, this frame. True if it doesn't move you.
static func braced(by: Vector2) -> bool:
	if not steady(): return false
	if by.length() < .8: return true
	if anchor.is_empty():
		# (on the side the push comes from, toward the hip it hangs from)
		var u := (-by).normalized()
		var hip := ArtifactFX.hip() - Run.P.position
		var off := u.rotated(.75 * signf(u.cross(hip) + .01)) * ArtifactData.PLUMB.far
		anchor = {"s": 0.0, "ends": -1.0, "off": off, "at": Run.P.position + off, "from": Run.P.position + off, "last": 0.0, "trail": []}
	anchor.last = anchor.s
	if anchor.ends >= 0 and anchor.s - anchor.ends < ArtifactData.PLUMB.rises:
		anchor.ends = -1.0
	return true


static func _anchored(dt: float) -> void:
	if anchor.is_empty(): return
	var w := anchor
	var d := ArtifactData.PLUMB
	var was: float = w.s
	w.s += dt
	if was < d.falls and w.s >= d.falls:
		w.from = Run.P.position + w.off
		Sound.play("hit_earth", w.from, -7, 1.35)
	if w.ends < 0:
		w.at = Run.P.position + w.off
		if w.s - w.last > maxf(d.holds, d.falls) or not steady() or not Run.P.drop.is_empty() or not Run.P.hop.is_empty(): w.ends = w.s
		if w.s > d.falls and (w.trail.is_empty() or w.trail[-1][0].distance_to(w.at) > 2): w.trail.append([w.at, w.s])
	elif w.s - w.ends > d.shuts:
		anchor = {}
		return
	# (the furrow shuts behind it)
	var long := 0.0
	for i in range(w.trail.size() - 1, 0, -1):
		long += w.trail[i][0].distance_to(w.trail[i - 1][0])
		if long > d.furrow or w.s - w.trail[i - 1][1] > 1.0:
			w.trail = w.trail.slice(i)
			break


## The felt soles: what the ground does under each of your steps as you run.
static var _step_at := Vector2.ZERO
static var _foot := 1
static func _treads() -> void:
	var P := Run.P
	var d := P.position.distance_to(_step_at)
	if not P.running or d > 90: _step_at = P.position
	elif d > 30:
		_foot = -_foot
		var a := _step_at.angle_to_point(P.position)
		_step_at = P.position
		if ArtifactData.SKY.has(Run.zone.id) or Run.zone.id == "gale": _act("step", .3, {"p": P.position + Vector2.from_angle(a + PI / 2) * 6 * _foot, "a": a, "grass": ArtifactData.GRASS.has(Run.zone.id)})


## (Combat) The warm stone: a creature's frost has touched you, and goes off as breath.
static var _warm := -9.0
static func breathes(from := Vector2.INF) -> void:
	if Run.time - _warm < ArtifactData.BREATHES: return
	_warm = Run.time
	_act("vapour", 1.0, {"a": Run.P.position.angle_to_point(from) if from != Vector2.INF else Run.P.facing() - PI / 2})
static func warmth() -> float: return 1 - clampf((Run.time - _warm - .2) / .45, 0, 1)


## (Smoke.puff) The bellows' breath, no farther than it pushes. (Hermit.murmur) The shell's sea.
static func breath(R: float) -> void: _act("breath", .75, {"p": Run.P.position, "R": R, "a": randf() * TAU, "leaves": ArtifactData.GRASS.has(Run.zone.id)})
static func sea() -> void:
	_act("sea", 3.6)
	acts[-1].t += .8      # (once you are in)

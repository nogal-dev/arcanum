class_name Artifacts
## What hangs from your belt (v0.120; what each does and says, in ArtifactData). Save.d.artifacts: have, in the order you found them;
## worn: those on a hook.

static var _next := 0.0          # when the canary sings again (Run.time)
static var _slow := 0.0          # what is left of its half second
static var sang := -9.0          # when it last sang, and when a spell last went out on the beat
static var on_beat := -9.0
static var _beats := -1
## The one you have just got, held up for a moment: {id, t}.
static var shown := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _d() -> Dictionary:
	if not Save.d.get("artifacts") is Dictionary: Save.d.artifacts = {"have": [], "worn": []}
	return Save.d.artifacts
static func has(id: String) -> bool: return Save.d.get("artifacts") is Dictionary and Save.d.artifacts.have.has(id)
static func any() -> bool: return Save.d.get("artifacts") is Dictionary and not Save.d.artifacts.have.is_empty()
static func worn(id: String) -> bool: return Save.d.get("artifacts") is Dictionary and Save.d.artifacts.worn.has(id)


## It is yours, and it hangs from your belt if there is a hook free.
static func give(id: String) -> void:
	if has(id): return
	var d := _d()
	d.have.append(id)
	var free: bool = d.worn.size() < ArtifactData.HOOKS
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
		while d.worn.size() >= ArtifactData.HOOKS: d.worn.pop_back()
		d.worn.append(id)


# ---------------------------------------------------------------- each frame (GameWorld)

static func reset() -> void:
	_slow = 0.0
	_next = 0.0
	cold_at = -99.0
	burning = false
	looking = {}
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
			if hidden(from) and Run.on_segment(P.x, P.y, t.x, t.y, t.x2, t.y2, t.w + P.r) >= 0: return true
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
	Run.line(P.x, P.y, by.x, by.y, Color("#cfefff"), 4)
	Run.ring(by.x, by.y, by.r + 14, Color("#cfefff"), .4)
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
		Run.line(P.x, P.y, P.x + u.x * ArtifactData.PULL, P.y + u.y * ArtifactData.PULL, Color("#d8c59a"), 5)
		P.position += u * ArtifactData.PULL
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
	Run.toast(T(ArtifactData.TIED_AGAIN), Color("#d8c59a"))


# ---------------------------------------------------------------- those you use (the "belt" key)

static var burning := false      # the blind lantern
static var looking := {}         # through the glass: {t, to, p}
static func dark() -> bool: return burning and worn("blind")


static func use() -> void:
	if worn("blind"):
		burning = not burning
		Sound.play("fizzle" if burning else "spark", Run.P.position, -4)
		Run.toast(T(ArtifactData.LIT if burning else ArtifactData.UNLIT), Color("#b8a8e0"))
		if burning: Hearth.go_out(ArtifactData.DARK_OUT)
	elif worn("glass"): _look()


## (Hearth) A campfire of yours, under the sky.
static func remember(p: Vector2) -> void:
	if ArtifactData.SKY.has(Run.zone.id): _d().fire = {"zone": Run.zone.id, "x": p.x, "y": p.y}


static func _busy() -> bool: return Run.fight > 0 or Sight.night or Lamps.night() or Tide.aboard() or Sinking.out() or ReedNight.mode() != "" or Beacon.mode() != "" or Run.zone.def.get("night", false) or Grip.busy() or not Run.P.hop.is_empty() or Run.P.storey != 0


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


## The plumb line: does this fall hurt?
static func soft_fall() -> bool: return worn("plumb")

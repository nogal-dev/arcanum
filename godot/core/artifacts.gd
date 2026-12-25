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
	sang = -9.0
	on_beat = -9.0
	shown = {}
	Engine.time_scale = 1.0


static func update(dt: float) -> void:
	if not shown.is_empty():
		shown.t += dt
		if shown.t > 4.5: shown = {}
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


## The plumb line: does this fall hurt?
static func soft_fall() -> bool: return worn("plumb")

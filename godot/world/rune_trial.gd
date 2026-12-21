class_name RuneTrial
extends Node2D
## Brannoc's errand and trial (v0.70; numbers and texts in RuneData). The chisels lie by the quarry bandits' camp while
## the errand is open. The trial is three seals in the tower's hall: they light in an order, then you strike them in
## that order with any spell before SEAL_TIME runs out. The seals are stand-ins in Run.E (like a Trouble's), so every
## form reaches them; Combat.hit_enemy hands their hits here. Drawn in code for now.

## The trial while it runs: {"order": [i...], "t": time in the phase, "phase": "show" / "go", "next": index, "seals": [Enemy]}
static var state := {}


static func T(s: String) -> String: return TranslationServer.translate(s)


static func lay(zone: Zone) -> void:
	end()
	if zone.has_node("RuneTrial"): return
	if zone.def.id != RuneData.CHISELS.zone and zone.def.id != "tower0": return
	var n := RuneTrial.new()
	n.name = "RuneTrial"
	n.z_index = 1
	zone.add_child(n)


## Where the chisels lie (by the quarry camp), or null.
static func chisels_at():
	var c = Bandits.camp_at(RuneData.CHISELS.zone)
	if c == null: return null
	return c + Vector2(RuneData.CHISELS.dx, RuneData.CHISELS.dy) * TroubleArt.TILE


static func chisels_near(zone: Zone, p: Vector2) -> bool:
	if zone.def.id != RuneData.CHISELS.zone or Runes._d().errand != "asked": return false
	var at = chisels_at()
	return at != null and p.distance_to(at) < 56


static func take_chisels() -> void:
	if Runes._d().errand != "asked": return
	Runes._d().errand = "found"
	Run.toast(T(RuneData.CHISELS_FOUND), Color("#b9a8ff"))
	Save.save()


static func start() -> void:
	end()
	var order := [0, 1, 2]
	order.shuffle()
	var seals := []
	for i in RuneData.SEALS.size():
		var s: Array = RuneData.SEALS[i]
		var e := Enemy.new()
		e.team = "enemy"
		e.position = Vector2(s[0], s[1])
		e.r = RuneData.SEAL_R
		e.hp = 1e9
		e.max = 1e9
		e.sp = 0
		e.def = {"id": "seal", "name": "", "c": "#000", "r": RuneData.SEAL_R, "sp": 0, "hp": 1e9, "dmg": 0, "xp": 0, "attacks": []}
		e.lvl = 0
		e.cd = 1e9
		e.hx = s[0]
		e.hy = s[1]
		e.trouble = "seal%d" % i
		e.visible = false
		Run.P.get_parent().add_creature(e)
		seals.append(e)
	state = {"order": order, "t": 0.0, "phase": "show", "next": 0, "seals": seals, "lit": []}
	Run.toast(T(RuneData.TRIAL_WATCH), Color("#b9a8ff"))


static func end() -> void:
	for e in state.get("seals", []):
		if is_instance_valid(e):
			Run.E.erase(e)
			e.queue_free()
	state = {}


static func hit(e: Enemy) -> void:
	if state.is_empty() or state.phase != "go": return
	var i := int(e.trouble.substr(4))
	if state.lit.has(i): return
	if state.order[state.next] != i: return _fail()
	state.lit.append(i)
	state.next += 1
	Run.ring(e.x, e.y, 40, "#ffd76a", .3)
	if state.next >= state.order.size(): _pass()


static func _fail() -> void:
	end()
	Run.toast(T(RuneData.TRIAL_FAIL), Color("#ff9a4a"))


static func _pass() -> void:
	end()
	var r := Runes._d()
	r.proven = true
	r.errand = ""
	Run.toast(T(RuneData.TRIAL_PASS), Color("#ffe08a"))
	Runes.learn()


func _process(dt: float) -> void:
	queue_redraw()
	if state.is_empty() or Run.mode != "play" or Run.quiet: return
	state.t += dt
	if state.phase == "show" and state.t >= RuneData.SEAL_SHOW * (state.order.size() + .5):
		state.phase = "go"
		state.t = 0.0
		Run.toast(T(RuneData.TRIAL_GO), Color("#ffe08a"))
	elif state.phase == "go" and state.t >= RuneData.SEAL_TIME: _fail()


func _draw() -> void:
	if get_parent().def.id == RuneData.CHISELS.zone:
		var at = chisels_at()
		if at == null or Runes._d().errand != "asked": return
		var p: Vector2 = at
		# a leather roll with the chisels' handles sticking out
		draw_rect(Rect2(p + Vector2(-14, -5), Vector2(28, 12)), Color("#6b4a2c"))
		for k in 3: draw_line(p + Vector2(-8 + k * 7, -5), p + Vector2(-8 + k * 7, -13), Color("#c9c2b0"), 2.5)
		if Run.talk_to == "chisels":
			Look.wtext(self, Look.BODY, 13, tr(RuneData.CHISELS_TAKE).format({"key": Controls.prompt("interact")}), p + Vector2(0, -26), Color("#ffd76a"))
		return
	if state.is_empty(): return
	for i in RuneData.SEALS.size():
		var s: Array = RuneData.SEALS[i]
		var c := Vector2(s[0], s[1])
		var on := false
		if state.phase == "show":
			var k := int(state.t / RuneData.SEAL_SHOW)
			on = k < state.order.size() and state.order[k] == i
		else:
			on = state.lit.has(i)
		var col := Color("#ffd76a") if on else Color("#7a6aa8", .7)
		draw_circle(c, RuneData.SEAL_R, Color(0, 0, 0, .35))
		draw_arc(c, RuneData.SEAL_R, 0, TAU, 32, col, 3, true)
		draw_arc(c, RuneData.SEAL_R * .55, 0, TAU, 24, col, 2, true)
		for a in 3:
			var ang := a * TAU / 3 - PI / 2
			draw_line(c + Vector2.from_angle(ang) * RuneData.SEAL_R * .55, c + Vector2.from_angle(ang) * RuneData.SEAL_R, col, 2, true)
	if state.phase == "go":
		var left: float = RuneData.SEAL_TIME - state.t
		Look.wtext(self, Look.BODY, 16, "%d" % ceili(left), Vector2(480, 260), Color("#ffe08a"))

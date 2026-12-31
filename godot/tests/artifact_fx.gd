extends "res://tests/orbits.gd"
## What the artifacts do is seen, and nothing pushes you with the plumb line (v0.192, ArtifactFX): node tools/godot/test.mjs artifact_fx <part>
## aplumb, adash: the plumb line; arope; aice; awarm; abell; aknot; afeet; asea; acost: what they take to draw. solo-<artifact>: filmed, from close.
const APARTS := ["aplumb", "adash", "arope", "aice", "awarm", "abell", "aknot", "afeet", "asea", "acost"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _afilm(a.trim_prefix("solo-"))
			return
	var only := args.filter(func(a): return a in APARTS)
	for part in APARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _walk(u: Vector2) -> void:
	for q in [["move_right", u.x], ["move_left", -u.x], ["move_down", u.y], ["move_up", -u.y]]:
		if q[1] > 0: Input.action_press(q[0], q[1])
		else: Input.action_release(q[0])


func _worn(id: String) -> void:
	await _open()
	_clean()
	Save.d.artifacts = {"have": [id], "worn": [id]}
	Artifacts.reset()
	await t.step(3)


func _shoved(by: Vector2, n := 60, each := false) -> float:
	var P: Player = t.player()
	var from := P.position
	for i in n:
		if i == 0 or each:
			P.kx += by.x
			P.ky += by.y
		await t.step(1)
	return P.position.distance_to(from)


func _aplumb() -> void:
	await _worn("plumb")
	var P: Player = t.player()
	var went := await _shoved(Vector2(700, 0))
	t.check(went < 1, "a blow doesn't move you (%.1f)" % went)
	t.check(Artifacts.anchor.is_empty() or Artifacts.anchor.ends >= 0, "and it comes up by itself")
	await t.step(60)
	t.check(Artifacts.anchor.is_empty(), "back on your belt")
	went = await _shoved(Vector2(25, 0), 60, true)
	t.check(went < 1 and Artifacts.anchor.ends < 0, "nor a wind that goes on (%.1f)" % went)
	var from := P.position
	_walk(Vector2(0, 1))
	went = await _shoved(Vector2(25, 0), 30, true)
	_walk(Vector2.ZERO)
	t.check(absf(P.position.x - from.x) < 1.5 and P.position.y - from.y > 50, "you walk through it as if it weren't there %s" % (P.position - from))
	t.check(Artifacts.anchor.trail.size() > 3, "and it ploughs along with you")
	Save.d.artifacts.worn = []
	Artifacts.reset()
	went = await _shoved(Vector2(700, 0))
	t.check(went > 60, "without it, it does (%.0f)" % went)
	var hp := P.hp
	Save.d.artifacts.worn = ["plumb"]
	P.iframes = 0
	Combat.hit_player(5, "earth", "orb", {"x": P.x + 60, "y": P.y})
	t.check(P.hp < hp, "a blow still hurts")
	hp = P.hp
	P.land(3)
	t.check(P.hp < hp, "and so does a fall, now")
	Combat.stun_e(P, .5)
	t.check(P.stun > 0, "and you can be stunned")


## Your own dash goes as far as ever, in the wind too.
func _adash() -> void:
	var got := []
	for on in [false, true]:
		await _worn("plumb" if on else "canary")
		var P: Player = t.player()
		await t.step(30)
		P.dash_cd = 0
		var from := P.position
		_walk(Vector2(1, 0))
		Input.action_press("dash")
		await t.step(2)
		Input.action_release("dash")
		for i in 40:
			if on: P.ky += 20
			await t.step(1)
		_walk(Vector2.ZERO)
		got.append(P.position - from)
	t.check(got[0].x > 100 and absf(got[0].x - got[1].x) < 6 and absf(got[1].y) < 1.5, "the same dash %s" % [got])


func _arope() -> void:
	await _worn("rope")
	var P: Player = t.player()
	var e := _doll(Vector2(60, 0))
	await t.step(2)
	var from := P.position
	P.hp = 0
	t.check(Artifacts.pull() and P.hp > 0, "it leaves you a thread")
	await t.step(12)
	t.check(P.position.distance_to(from) < 4, "it goes tight first")
	await t.step(30)
	t.check(absf(P.position.distance_to(from) - ArtifactData.PULL) < 4 and P.position.x < from.x, "and pulls you away (%.0f)" % P.position.distance_to(from))
	t.check(P.hop.is_empty() and P.iframes > 0, "on your feet, and still safe")
	t.check(not Artifacts.pull(), "once")
	await t.step(150)
	t.check(not Artifacts.acting("rope"), "and it is back on your belt")
	Artifacts.rest()
	t.check(Artifacts.acting("coil") and Artifacts.pull(), "rested, it is wound up again")
	e.hp = 0


func _aice() -> void:
	await _worn("frostheart")
	var P: Player = t.player()
	var e := _doll(Vector2(50, 10))
	await t.step(2)
	Combat.hit_player(3, "earth", "orb", {"x": e.x, "y": e.y, "who": e.def.id})
	t.check(e.frozen > .5 and Artifacts.acting("ice"), "whoever hit you is shut in ice (%.2f)" % e.frozen)
	var n := 0
	while e.frozen > 0 and n < 200:
		P.hp = P.max
		await t.step(1)
		n += 1
	await t.step(6)
	t.check(Artifacts.acts.any(func(q): return q.k == "ice" and q.has("over")), "and it breaks as it ends (%d)" % n)


func _awarm() -> void:
	await _worn("warmstone")
	var P: Player = t.player()
	for i in 60:
		P.hp = P.max
		P.iframes = 0
		if i % 6 == 0: Combat.hit_player(1, "frost", "orb", {"x": P.x + 60, "y": P.y})
		await t.step(1)
	var n := Artifacts.acts.filter(func(q): return q.k == "vapour").size()
	t.check(P.st.frost <= 0 and P.frozen <= 0 and n == 2, "ten times in a second, two breaths and no cold (%d)" % n)


func _abell() -> void:
	await _worn("handbell")
	var e := _doll(Vector2(120, 0))
	Artifacts.full = 1.0
	Artifacts.tint = "wind"
	Artifacts.use()
	await t.step(4)
	t.check(Artifacts.acting("toll") and ArtifactFX._dazes.has(e), "it rings, and he has the marks round him")
	await t.step(260)
	t.check(not ArtifactFX._dazes.has(e), "and then he hasn't")
	await _worn("bellows")
	Smoke.puff()
	t.check(Artifacts.acting("breath") and Artifacts.acts[-1].R == SmokeData.PUFF_R, "the bellows' breath is seen as far as it pushes")


func _aknot() -> void:
	await _worn("knot")
	var P: Player = t.player()
	for i in 6: Run.PR.append(Spells.proj({"team": "enemy", "x": P.x + 150, "y": P.y - 60 + 24 * i, "vx": 0.0, "vy": 1.0, "life": 9.0, "el": "earth", "dmg": 1.0}))
	Artifacts.full = 1.0
	Artifacts.use()
	await t.step(40)
	t.check(Artifacts.still() and not Artifacts.acting("loose"), "tied")
	await t.step(145)
	t.check(not Artifacts.still() and Artifacts.acting("loose"), "and undone")
	Run.PR.clear()


func _afeet() -> void:
	await _worn("soles")
	var P: Player = t.player()
	_walk(Vector2(1, 0))
	await t.step(30)
	t.check(not Artifacts.acting("step"), "walking, nothing")
	Input.action_press("run")
	await t.step(30)
	t.check(Artifacts.acting("step") == ArtifactData.SKY.has(Run.zone.id), "running, the ground gives (%s)" % Run.zone.id)
	Input.action_release("run")
	_walk(Vector2.ZERO)


func _asea() -> void:
	await _worn("shell")
	Hermit.murmur(Run.zone)
	t.check(Artifacts.acting("sea") == Hermit.secret_in(Run.zone.id), "it murmurs only where something is left (%s)" % Hermit.secret_in(Run.zone.id))


func _acost() -> void:
	await _worn("knot")
	var P: Player = t.player()
	for i in 40: Run.PR.append(Spells.proj({"team": "enemy", "x": P.x + 60 * cos(i) + 4 * i, "y": P.y + 150 * sin(i * 2.0), "vx": 0.0, "vy": 1.0, "life": 9.0, "el": "earth", "dmg": 1.0}))
	var time_ := func(secs: int) -> float:
		var began := Time.get_ticks_usec()
		for i in secs: await t.get_tree().process_frame
		return (Time.get_ticks_usec() - began) / 1000.0 / secs
	Engine.max_fps = 0
	var plain: float = await time_.call(50)
	Artifacts.full = 1.0
	Artifacts.use()
	await t.step(30)
	var tied: float = await time_.call(50)
	t.check(tied - plain < 9, "forty tied at once: %.1f ms more a frame (%.1f)" % [tied - plain, plain])
	Run.PR.clear()


# ---------------------------------------------------------------- films

func _afilm(id: String) -> void:
	await _worn(id)
	var P: Player = t.player()
	var c := P.position
	var foes := []
	var mid := Vector2.ZERO
	var secs := 3.0
	var zoom := 2.6
	var hits := 0
	match id:
		"rope":
			foes = [_doll(Vector2(62, 0))]
			mid = Vector2(-90, 0)
			secs = 5.4
			zoom = 2.0
		"frostheart":
			foes = [_doll(Vector2(52, 6), "normal", "spiker")]
		"bellows": foes = [_doll(Vector2(60, 20)), _doll(Vector2(-50, -50)), _doll(Vector2(10, 90))]
		"handbell":
			foes = [_doll(Vector2(110, 40)), _doll(Vector2(-130, -40), "normal", "spiker"), _doll(Vector2(60, -110))]
			secs = 3.6
			zoom = 1.7
		"knot":
			secs = 4.2
			zoom = 2.0
			mid = Vector2(80, 0)
		"plumb": secs = 5.0
		"soles":
			secs = 2.6
			mid = Vector2(170, 0)
			zoom = 2.0
		"shell": secs = 3.8
	var cam := _camera(c + mid, zoom)
	await t.step(20)
	Run.TX.clear()
	for i in int(secs * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0
			for e in foes: e.hp = 9999.0
			var now := absf(s - .5) < .005
			match id:
				"rope":
					if now:
						P.iframes = 0
						Combat.hit_player(9999, "earth", "orb", {"x": foes[0].x, "y": foes[0].y})
					elif absf(s - 3.9) < .005: Artifacts.rest()
				"frostheart":
					P.hp = P.max
					if now: Combat.hit_player(3, "earth", "orb", {"x": foes[0].x, "y": foes[0].y, "who": foes[0].def.id})
				"bellows": if now: Smoke.puff()
				"handbell":
					Artifacts.tint = "water"
					if now:
						Artifacts.full = 1.0
						Artifacts.use()
					if absf(s - 1.8) < .005: Combat.hit_enemy(foes[1], 1, "wind", Rules.mods_for("wind", "orb"), {"form": "orb"})
				"warmstone":
					P.hp = P.max
					if now or absf(s - 1.6) < .005 or absf(s - 2.1) < .005:
						P.iframes = 0
						Combat.hit_player(2, "frost", "orb", {"x": P.x + 70, "y": P.y - 20})
				"knot":
					P.hp = P.max
					if i in [0, 6, 12] and sub == 0:
						var y: float = [-70.0, 10.0, 80.0][i / 6]
						Run.PR.append(Spells.proj({"team": "enemy", "x": P.x + 260, "y": P.y + y, "vx": -230.0, "vy": -y * .2, "life": 6.0, "el": ["fire", "frost", "earth"][i / 6], "dmg": 1.0, "r": [8, 13, 20][i / 6]}))
					if absf(s - .75) < .005:
						Artifacts.full = 1.0
						Artifacts.use()
				"plumb":
					if now: P.kx = -700
					if s > 2.2 and s < 4.0: P.kx -= 20
					_walk(Vector2(0, .6) if s > 2.6 and s < 3.6 else Vector2.ZERO)
				"soles":
					_walk(Vector2(1, .15 * sin(s * 4)))
					Input.action_press("run")
				"shell": if absf(s - .1) < .005: Artifacts.sea()
			cam.global_position = c + mid
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/art-%s-%03d.jpg" % [LOOK, id, i], .92)
	Input.action_release("run")
	_walk(Vector2.ZERO)
	t.check(true, "filmed")

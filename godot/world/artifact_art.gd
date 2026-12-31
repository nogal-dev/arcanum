class_name ArtifactArt
## How the artifacts look (v0.120): drawn by code until the Cartographer's arrive. Each in a square of 1 round `at`, times `s`; the
## same drawing serves for the ground, the book and, small, the belt, so each has to be told by its outline.

const BRASS := Color("#d9a441")
const DARK := Color("#3a2a14")


static func draw(ci: CanvasItem, id: String, at: Vector2, s: float, t := 0.0, glow := 0.0, shadow := true) -> void:
	var p := func(x: float, y: float) -> Vector2: return at + Vector2(x, y) * s
	if shadow: ci.draw_circle(at + Vector2(.05, .1) * s, s * .36, Color(0, 0, 0, .28), true, -1, true)
	match id:
		"canary": _piece(ci, "canary-sing" if glow > .35 else "canary-still", at, s)
		"heartbeat":
			if glow > 0: for i in 4: ci.draw_circle(at, s * (.36 + .1 * i), Color(1, .42, .12, .1 * glow), true, -1, true)
			_piece(ci, "heartbeat-body", at, s)
			_piece(ci, "heartbeat-light", at, s, Color(1, 1, 1, .35 + .65 * glow))
		"plumb":
			# a long drop of pale stone with a hole at the top, on its cord
			ci.draw_polyline(PackedVector2Array([p.call(.02, -.2), p.call(.06, -.34), p.call(-.04, -.47)]), Color("#2a2018"), .07 * s, true)
			ci.draw_polyline(PackedVector2Array([p.call(.02, -.2), p.call(.06, -.34), p.call(-.04, -.47)]), Color("#b59a72"), .04 * s, true)
			var drop := PackedVector2Array()
			for q in [[-.09, -.25], [.1, -.25], [.19, -.08], [.18, .12], [.02, .46], [-.15, .12], [-.17, -.08]]: drop.append(p.call(q[0], q[1]))
			ci.draw_colored_polygon(drop, Color("#77725f"))
			ci.draw_colored_polygon(PackedVector2Array([drop[0], p.call(.0, -.25), p.call(.02, .46), drop[5], drop[6]]), Color("#aaa597"))
			ci.draw_circle(p.call(.01, -.17), .045 * s, Color("#2a2420"), true, -1, true)
			for k in 3: ci.draw_line(p.call(-.15 + .02 * k, -.02 + .09 * k), p.call(.17 - .025 * k, -.02 + .09 * k), Color("#4e4a42", .8), .02 * s, true)
			_edge(ci, drop, s)

		"soles":
			# a pair of thick felt soles, stitched round, tied together with a cord
			for k: float in [1.0, -1.0]:
				var sole := PackedVector2Array()
				for q in [[-.1, -.36], [.05, -.4], [.14, -.26], [.13, -.02], [.09, .14], [.12, .32], [0, .41], [-.11, .32], [-.08, .12], [-.14, -.08]]: sole.append(p.call(k * (q[0] + .19), q[1] + .03 * k))
				ci.draw_colored_polygon(sole, Color("#9a6f52") if k > 0 else Color("#ac8060"))
				var seam := PackedVector2Array()
				var mid: Vector2 = p.call(k * .19, .03 * k)
				for q in sole: seam.append(mid + (q - mid) * .72)
				for i in seam.size(): ci.draw_dashed_line(seam[i], seam[(i + 1) % seam.size()], Color("#e6cfa8", .85), .022 * s, .06 * s)
				_edge(ci, sole, s)
			ci.draw_polyline(PackedVector2Array([p.call(-.18, -.36), p.call(-.06, -.49), p.call(.07, -.49), p.call(.2, -.34)]), Color("#d8c39a"), .04 * s, true)

		"frostheart":
			# a lump of old ice with a small light shut in it, cut like a heart that isn't a drawing of one
			var ice := PackedVector2Array()
			for q in [[-.28, -.2], [-.12, -.34], [.04, -.24], [.2, -.33], [.32, -.12], [.2, .16], [.02, .42], [-.2, .2], [-.33, -.02]]: ice.append(p.call(q[0], q[1]))
			var beat := .5 + .5 * sin(t * 1.6) if glow <= 0 else glow
			for i in 3: ci.draw_circle(at, s * (.34 + .1 * i), Color(.55, .84, 1, .09 * beat), true, -1, true)
			ci.draw_colored_polygon(ice, Color("#7fbddc"))
			for f in [[0, 1, 2], [2, 3, 4], [6, 7, 8]]: ci.draw_colored_polygon(PackedVector2Array([ice[f[0]], ice[f[1]], ice[f[2]], p.call(.0, .02)]), Color("#c6e8f6") if f[0] < 4 else Color("#5b9abf"))
			ci.draw_circle(p.call(.0, .03), (.085 + .035 * beat) * s, Color("#e9faff"), true, -1, true)
			ci.draw_arc(p.call(.02, -.4), .07 * s, 0, TAU, 14, Color("#8a96a0"), .035 * s, true)
			_edge(ci, ice, s)
		"rope":
			# a coil of rope seen from above, with its knots, and the end hanging
			for r: float in [.34, .25, .16]:
				ci.draw_arc(p.call(0, 0), r * s, 0, TAU, 40, Color("#2b1f12"), .105 * s, true)
				ci.draw_arc(p.call(0, 0), r * s, 0, TAU, 40, Color("#c4a878") if r > .2 else Color("#b0935f"), .07 * s, true)
				for i in 14: ci.draw_line(p.call(cos(i * .449) * (r - .03), sin(i * .449) * (r - .03)), p.call(cos(i * .449 + .16) * (r + .03), sin(i * .449 + .16) * (r + .03)), Color("#7d6238"), .018 * s, true)
			for a: float in [.4, 2.2, 3.7, 5.3]:
				ci.draw_circle(p.call(cos(a) * .34, sin(a) * .34), .085 * s, Color("#2b1f12"), true, -1, true)
				ci.draw_circle(p.call(cos(a) * .34, sin(a) * .34), .062 * s, Color("#e0c898"), true, -1, true)
			ci.draw_polyline(PackedVector2Array([p.call(.3, .16), p.call(.4, .3), p.call(.33, .46)]), Color("#2b1f12"), .1 * s, true)
			ci.draw_polyline(PackedVector2Array([p.call(.3, .16), p.call(.4, .3), p.call(.33, .45)]), Color("#c4a878"), .065 * s, true)

		"blind":
			# a small black lantern whose window is darker than its iron, with a rim of cold violet
			var body := PackedVector2Array()
			for q in [[-.2, -.18], [.2, -.18], [.26, .3], [.18, .4], [-.18, .4], [-.26, .3]]: body.append(p.call(q[0], q[1]))
			if glow > 0: for i in 4: ci.draw_circle(p.call(0, .1), s * (.34 + .13 * i), Color(.02, .01, .06, .2 * glow), true, -1, true)
			ci.draw_arc(p.call(0, -.3), .15 * s, PI, TAU, 16, Color("#17110d"), .09 * s, true)
			ci.draw_arc(p.call(0, -.3), .15 * s, PI, TAU, 16, Color("#5a5468"), .045 * s, true)
			ci.draw_colored_polygon(body, Color("#3a3546"))
			ci.draw_colored_polygon(PackedVector2Array([p.call(-.25, -.17), p.call(.25, -.17), p.call(.13, -.32), p.call(-.13, -.32)]), Color("#565066"))
			ci.draw_circle(p.call(0, .1), .165 * s, Color("#8a74c8"), true, -1, true)
			ci.draw_circle(p.call(0, .1), .14 * s, Color("#050308"), true, -1, true)
			ci.draw_arc(p.call(0, .1), (.07 + .015 * sin(t * 3)) * s, 0, TAU, 20, Color("#4a3a80"), .025 * s, true)
			_edge(ci, body, s)
		"shell":
			# a conch from above: a spiral that opens into its pink mouth
			var out := PackedVector2Array()
			for q in [[-.02, -.42], [.12, -.3], [.24, -.16], [.32, .02], [.28, .22], [.12, .4], [-.04, .44], [-.18, .3], [-.27, .1], [-.25, -.1], [-.14, -.26]]: out.append(p.call(q[0], q[1]))
			ci.draw_colored_polygon(out, Color("#e8cfa8"))
			var lips := PackedVector2Array()
			for q in [[.06, -.1], [.2, .0], [.2, .2], [.06, .36], [-.04, .36], [-.02, .12]]: lips.append(p.call(q[0], q[1]))
			ci.draw_colored_polygon(lips, Color("#d98878"))
			ci.draw_colored_polygon(PackedVector2Array([p.call(.06, .0), p.call(.13, .1), p.call(.06, .28), p.call(.01, .14)]), Color("#7a3a3a"))
			for i in 3: ci.draw_arc(p.call(-.03, -.3 + i * .13), (.09 + i * .06) * s, PI * .95, TAU * 1.02, 14, Color("#a87a50"), .028 * s, true)
			for i in 4: ci.draw_circle(p.call(-.13 - .025 * i, -.17 + i * .11), .03 * s, Color("#b88a5c"), true, -1, true)
			_edge(ci, out, s)
		"handbell":
			# a small bronze bell with a turned handle; what your spells have put in it shows through its side
			var lip := PackedVector2Array()
			for q in [[-.13, -.1], [.13, -.1], [.19, .12], [.3, .32], [-.3, .32], [-.19, .12]]: lip.append(p.call(q[0], q[1]))
			ci.draw_line(p.call(0, -.42), p.call(0, -.1), DARK, .15 * s, true)
			ci.draw_line(p.call(0, -.4), p.call(0, -.1), Color("#8a5a34"), .09 * s, true)
			ci.draw_circle(p.call(0, -.42), .09 * s, DARK, true, -1, true)
			ci.draw_circle(p.call(0, -.42), .065 * s, Color("#a8703f"), true, -1, true)
			ci.draw_colored_polygon(lip, BRASS)
			if glow > 0:
				var y := lerpf(.32, -.1, glow)
				var half := func(v: float) -> float: return .13 + (v + .1) * .27 if v < .12 else .19 + (v - .12) * .55
				var fill := PackedVector2Array([p.call(-.3, .32), p.call(.3, .32)])
				if y < .12: fill.append(p.call(.19, .12))
				fill.append(p.call(half.call(y), y))
				fill.append(p.call(-half.call(y), y))
				if y < .12: fill.append(p.call(-.19, .12))
				ci.draw_colored_polygon(fill, Color(Color(MagicData.ELEMENTS[Artifacts.tint].c) if Artifacts.tint != "" else BRASS, .75))
			ci.draw_line(p.call(-.09, -.04), p.call(-.2, .26), Color(1, .95, .75, .7), .04 * s, true)
			_edge(ci, lip, s)
			ci.draw_line(p.call(-.32, .33), p.call(.32, .33), DARK, .11 * s, true)
			ci.draw_line(p.call(-.31, .33), p.call(.31, .33), BRASS.lightened(.2), .055 * s, true)
			ci.draw_circle(p.call(0, .4), .06 * s, DARK, true, -1, true)
		"stake", "iron":
			_ash(ci, id, at, s)
			if glow > 0: _ash(ci, id, at, s, Color(2.4, 1.5, .7, .55 * glow))      # (what your blows have put in it)
		"warmstone":
			var beat := .7 + .3 * sin(t * 2.2)
			if glow > 0: for i in 4: ci.draw_circle(at, s * (.36 + .12 * i), Color(1, .5, .16, .16 * glow * beat), true, -1, true)
			_ash(ci, id, at, s, Color.WHITE.lerp(Color(1.35, 1.2, 1.1), glow * beat))
		"bellows": _ash(ci, id, at, s)
		"knot":
			# two loops of rope pulled through each other, their ends hanging, and a white feather held in the middle
			if glow > 0: for i in 3: ci.draw_circle(at, s * (.36 + .1 * i), Color(.87, .93, .97, .12 * glow), true, -1, true)
			var loops := []
			for k in [-1, 1]:
				var line := PackedVector2Array()
				for i in 25:
					var u := i / 24.0 * TAU
					line.append(p.call(k * (.17 + .19 * cos(u)), -.08 + .17 * sin(u) + .05 * k * cos(u)))
				loops.append(line)
				loops.append(PackedVector2Array([p.call(k * .04, .02), p.call(k * .15, .2), p.call(k * .13, .42)]))
			ci.draw_colored_polygon(PackedVector2Array([p.call(-.03, .05), p.call(.1, -.24), p.call(.2, -.46), p.call(.05, -.33)]), Color("#f4f8fb"))
			for q in loops: ci.draw_polyline(q, DARK, .15 * s, true)
			for q in loops: ci.draw_polyline(q, Color("#c9b088"), .095 * s, true)
			for q in loops: for i in range(1, q.size(), 2): ci.draw_circle(q[i], .018 * s, Color("#8f7650"), true, -1, true)
			ci.draw_circle(p.call(0, -.02), .115 * s, DARK, true, -1, true)
			ci.draw_circle(p.call(0, -.02), .085 * s, Color("#d8c29a"), true, -1, true)
		"feather":
			# a long white feather, a little bent, its barbs parting near the tip; full, it stands and stirs
			var a := -1.05 + (.10 * sin(t * 5) if glow >= 1 else .02 * sin(t * 1.4))
			if glow > 0: for i in 3: ci.draw_circle(at, s * (.34 + .11 * i), Color(.88, .95, 1, .12 * glow), true, -1, true)
			var u := Vector2.from_angle(a)
			var n := u.orthogonal()
			var spine := PackedVector2Array()
			var vane := PackedVector2Array()
			var back := PackedVector2Array()
			for i in 13:
				var k := i / 12.0
				var c := at + (u * (k - .5) + n * .10 * sin(PI * k)) * s * .96
				spine.append(c)
				var wide := s * .17 * sin(PI * clampf((k - .16) / .84, 0, 1) * .5 + .02) * (1 - pow(maxf(0, k - .72) / .28, 2) * .94) if k > .16 else s * .01
				vane.append(c + n * wide)
				back.append(c - n * wide * .8)
			back.reverse()
			var shape := vane + back
			ci.draw_colored_polygon(shape, Color("#f2f7fb"))
			for i in range(3, 12): ci.draw_line(spine[i], spine[i] + (u * .10 + n * (.12 if i % 2 else -.10)) * s, Color("#a9bccb"), .022 * s, true)
			_edge(ci, shape, s)
			ci.draw_polyline(spine, Color("#7d8f9e"), .035 * s, true)
		"spy":
			# a brass tube in three draws, its eyepiece near, the big glass far
			var u := Vector2.from_angle(-.62)
			var n := u.orthogonal()
			for q in [[-.46, -.16, .085, "#8a6a34"], [-.18, .12, .115, "#b98d46"], [.10, .44, .15, "#6b3f2a"]]:
				var a: Vector2 = at + u * q[0] * s
				var z: Vector2 = at + u * q[1] * s
				ci.draw_line(a, z, DARK, (q[2] * 2 + .07) * s, true)
				ci.draw_line(a, z, Color(q[3]), q[2] * 2 * s, true)
				ci.draw_line(a - n * q[2] * .45 * s, z - n * q[2] * .45 * s, Color(1, 1, 1, .32), q[2] * .4 * s, true)
			for q in [[-.17, .125], [.11, .165], [.43, .17]]: ci.draw_line(at + u * q[0] * s - n * q[1] * s, at + u * q[0] * s + n * q[1] * s, BRASS, .06 * s, true)
			ci.draw_line(at + u * .47 * s - n * .12 * s, at + u * .47 * s + n * .12 * s, Color("#bfe6ee"), .045 * s, true)
		"glass":
			# a wedge broken off a great lens: its rings cross it, and one side is still ground smooth
			var cut := PackedVector2Array()
			for q in [[-.34, .22], [-.24, -.2], [-.02, -.4], [.22, -.27], [.36, .04], [.2, .3], [-.06, .4]]: cut.append(p.call(q[0], q[1]))
			if glow > 0: for i in 3: ci.draw_circle(at, s * (.38 + .1 * i), Color(.75, 1, .92, .1 * glow), true, -1, true)
			ci.draw_colored_polygon(cut, Color("#79b8b2"))
			ci.draw_colored_polygon(PackedVector2Array([cut[1], cut[2], cut[3], p.call(.02, -.04)]), Color("#d4f4ec"))
			ci.draw_colored_polygon(PackedVector2Array([cut[4], cut[5], p.call(.02, -.04)]), Color("#4f8f92"))
			for r: float in [.3, .45, .6]: ci.draw_arc(p.call(-.34, .4), r * s, -1.25, -.3, 16, Color("#eafff8", .8), .03 * s, true)
			ci.draw_circle(p.call(-.06, -.18), .035 * s, Color.WHITE, true, -1, true)
			_edge(ci, cut, s)


static func _edge(ci: CanvasItem, pts: PackedVector2Array, s: float) -> void:
	var q := pts.duplicate()
	q.append(pts[0])
	ci.draw_polyline(q, Color("#17110d"), .045 * s, true)


## One of the Cartographer's (v0.131); hanging from the belt, the one it draws small.
static func _piece(ci: CanvasItem, n: String, at: Vector2, s: float, tone := Color.WHITE) -> void:
	var small := s < 34
	var side := s * (1.45 if small else 1.12)
	ci.draw_texture_rect(Quarry.pic(n + ("-belt" if small else "")), Rect2(at - Vector2.ONE * side / 2, Vector2.ONE * side), false, tone)


## And the Cinder Road's (v0.144.1): each fills its square, inside a frame twice as wide.
static func _ash(ci: CanvasItem, n: String, at: Vector2, s: float, tone := Color.WHITE) -> void:
	var side := s * 2.5
	ci.draw_texture_rect(AshArt.pic(n), Rect2(at - Vector2.ONE * side / 2, Vector2.ONE * side), false, tone)


## What hangs from your belt, small, on the side your grimoire doesn't (in the sprite's own space).
static func on_belt(ci: CanvasItem, hip: Vector2, sc: float, side: int, sway: float) -> void:
	for id in Artifacts._d().worn:
		var at := _hook(hip, sc, side) + Vector2(0, sway * sc)
		if id == "shell" and Artifacts.acting("sea"): at.x += sin(Run.time * 38) * .8
		ci.draw_line(at + Vector2(side * 7, -6) * sc, at + Vector2(0, -8) * sc, Color("#3a2618"), 3 * sc, true)
		# (out of its place while it is at work)
		if id == "plumb" and Artifacts.anchor.get("ends", 0.0) < 0 or id == "rope" and Artifacts.acting("rope"): continue
		draw(ci, id, at, 21 * sc, Run.time, lit(id))
static func _hook(hip: Vector2, sc: float, side: int) -> Vector2: return Vector2(-hip.x - side * 5.0 * sc, hip.y + 2.0 * sc)
static func hook() -> Vector2:
	var race: String = Save.d.get("race", "human")
	return _hook(Player.hip(race), Player.SIZE.get(race, 1.0), Player.hand_side())


## How much of its light it gives now.
static func lit(id: String) -> float:
	if id == "heartbeat": return Artifacts.glow()
	if id == "warmstone": return Artifacts.warmth()
	if id == "blind": return 1.0 if Artifacts.dark() else 0.0
	if id in ["handbell", "stake", "iron", "knot", "feather"]: return Artifacts.full
	if id == "glass": return clampf(Artifacts.looking.get("t", 0.0) / ArtifactData.LOOKS, 0, 1)
	return clampf(1.4 - (Run.time - Artifacts.sang) * 1.2, 0, 1) if id == "canary" else 0.0


## Over your head for a moment when you get one; and the canary's notes, and the beat a spell went out on.
static func over_head(ci: CanvasItem) -> void:
	if not Artifacts.shown.is_empty():
		var t: float = Artifacts.shown.t
		var k := smoothstep(0, .35, t) * (1 - smoothstep(3.9, 4.5, t))
		var at := Vector2(0, -74 - 10 * smoothstep(0, .5, t))
		var c := Color(ArtifactData.ITEMS[Artifacts.shown.id].c)
		for i in 5: ci.draw_circle(at, 26 + 7 * i, Color(c, .055 * k), true, -1, true)
		ci.draw_set_transform(at, 0, Vector2.ONE * k)
		draw(ci, Artifacts.shown.id, Vector2.ZERO, 56, Run.time, .5 + .5 * sin(Run.time * 5), false)
		ci.draw_set_transform(Vector2.ZERO)
	if not Artifacts.looking.is_empty():
		var k: float = clampf(Artifacts.looking.t / ArtifactData.LOOKS, 0, 1)
		for i in 3: ci.draw_arc(Vector2.ZERO, 30 + 9 * i, Run.time * (1.2 + i * .5), Run.time * (1.2 + i * .5) + TAU * k, 40, Color("#c8fff0", .75 - .2 * i), 3 - i * .6, true)
	if not Artifacts.planted.is_empty():      # (the line round the stake, on the ground, and the stake itself)
		var o: Vector2 = Artifacts.planted.p - Run.P.position
		var k: float = smoothstep(0, .25, Run.time - Artifacts.planted.at) * smoothstep(0, .8, Artifacts.planted.t)
		ci.draw_circle(o, ArtifactData.STAKE_R, Color(1, .85, .55, .06 * k), true, -1, true)
		for i in 24: ci.draw_arc(o, ArtifactData.STAKE_R, TAU * i / 24 + Run.time * .12, TAU * (i + .62) / 24 + Run.time * .12, 6, Color(1, .86, .56, .85 * k), 4, true)
		draw(ci, "stake", o, 34, Run.time, k, false)
	if not Artifacts.winged.is_empty(): _wings(ci)
	if Artifacts.branded != null and is_instance_valid(Artifacts.branded):
		var e := Artifacts.branded
		var o := e.position - Run.P.position + Vector2(0, -e.r - 26)
		ci.draw_circle(o, 13, Color(0, 0, 0, .5), true, -1, true)
		ci.draw_arc(o, 10, 0, TAU, 28, Color("#ff7a3a"), 3, true)
		ci.draw_line(o + Vector2(-3, -5), o + Vector2(-3, 5), Color("#ff7a3a"), 2.6, true)
		for y in [-2.5, 2.5]: ci.draw_arc(o + Vector2(-2, y), 2.6, -PI / 2, PI / 2, 8, Color("#ff7a3a"), 2.4, true)
	var s := Run.time - Artifacts.sang
	if s < 1.1:
		for i in 3:
			var q := s * 1.3 - i * .16
			if q <= 0 or q > 1: continue
			ci.draw_arc(Vector2(-12, -8), 16 + 40 * q, -2.6 - i * .1, -.6, 20, Color("#ffd97a", (1 - q) * .9), 3, true)
	var b := Run.time - Artifacts.on_beat
	if b < .5: ci.draw_arc(Vector2.ZERO, 18 + 60 * b, 0, TAU, 40, Color("#ff8a4a", (1 - b * 2) * .9), 3, true)


## She, over you, and the air she moves: the young one; or, if there was never any friendship, a great shadow going round.
static func _wings(ci: CanvasItem) -> void:
	var q: Dictionary = Artifacts.winged
	var k: float = smoothstep(0, .5, ArtifactData.WINGS_FOR - q.t) * smoothstep(0, .6, q.t)
	var since: float = Run.time - q.beat
	if since < .7:
		for i in 14:
			var a: float = TAU * i / 14 + q.n * .7
			var r: float = 40 + (ArtifactData.WINGS_FAR - 40) * smoothstep(0, 1, since / .7) - (i % 3) * 14
			ci.draw_arc(Vector2.ZERO, r, a, a + .3, 10, Color(1, 1, 1, .62 * (1 - since / .7)), 3.4 * (1 - since / .7) + 1, true)
	var a: float = Run.time * .9
	var frame := "crag/chick-fly%d" % (1 + int(Run.time * 13) % 4)
	if Chick.friend():
		var p := Vector2.from_angle(a) * 16 + Vector2(0, -34 - 120 * (1 - k))
		ci.draw_texture_rect(Skies.soft(), Rect2(Vector2(14, 22) - Vector2(56, 42), Vector2(112, 84)), false, Color(0, 0, 0, .26 * k))
		AshArt.put(ci, frame, p, a + PI / 2 + .3, 1.55, Color(1, 1, 1, k * .94))
	else: AshArt.put(ci, frame, Vector2.from_angle(a) * 40, a + PI, 5.2, Color(0, 0, 0, .30 * k))

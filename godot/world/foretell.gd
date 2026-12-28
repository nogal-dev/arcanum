class_name Foretell
## The warnings you have earned (docs/bestiary.md): once you understand one of a creature's attacks, you see it coming
## a moment before it casts, as a red sign whose shape says what is coming and where: ripples spreading from it for a
## nova, a line for a lance, a ring closing at your feet for a trap... It shows nothing you haven't learned, and it
## comes before the attack's own warning, which everyone sees.

const C := Color("#ff4438")
const EDGE := Color(.12, .01, .02, .55)
const LEAD := .6        # seconds before it casts


## How near a creature is to an attack you understand: 0 (nothing to show) to 1 (now).
static func near(e: Enemy) -> float:
	if not Save.settings.get("foretell", true): return 0.0
	var k := coming(e)
	return k if k > 0 and Bestiary.reads(e.def.id, next(e).el, next(e).form) else 0.0


## The same, whether you understand it or not.
static func coming(e: Enemy) -> float:
	if e.def.attacks.is_empty() or e.def.id == "deaf" or e.trouble != "" or e.yielded != "" or not e.aggro or e.hp <= 0 or e.stun > 0 or e.frozen > 0: return 0.0
	if e.cd > LEAD or Run.P.hp <= 0 or ArchiveMaster.is_it(e) and ArchiveMaster.hidden(): return 0.0
	var a := next(e)
	# (ready, and waiting for you to come within reach: the sign shows as you get close)
	var reach: float = a.range * (1 + Heights.reach(Run.zone, e.position, Run.P.position)) + 20
	if e.position.distance_to(Run.P.position) > reach + 60: return 0.0
	return clampf(1 - e.cd / LEAD, .02, 1)


static func next(e: Enemy) -> Dictionary: return e.def.attacks[e.atk_idx % e.def.attacks.size()]


static func draw(ci: CanvasItem) -> void:
	for e: Enemy in Run.E:
		var k := near(e)
		if k > 0: sign_of(ci, String(next(e).form), e.position, e.r, Run.P.position, float(next(e).range), k)


static func _arc(ci: CanvasItem, at: Vector2, r: float, a: float, b: float, w: float, al: float) -> void:
	ci.draw_arc(at, r, a, b, 40, Color(EDGE, EDGE.a * al), w + 2.5, true)
	ci.draw_arc(at, r, a, b, 40, Color(C, al), w, true)


static func _path(ci: CanvasItem, pts: PackedVector2Array, w: float, al: float) -> void:
	ci.draw_polyline(pts, Color(EDGE, EDGE.a * al), w + 2.5, true)
	ci.draw_polyline(pts, Color(C, al), w, true)


static func _head(ci: CanvasItem, tip: Vector2, dir: Vector2, s: float, al: float) -> void:
	var n := dir.orthogonal()
	_path(ci, PackedVector2Array([tip - dir * s + n * s * .8, tip, tip - dir * s - n * s * .8]), 3, al)


## The sign of one form: from a body of radius r at `at`, toward `to`, k from 0 to 1 as the attack comes.
static func sign_of(ci: CanvasItem, form: String, at: Vector2, r: float, to: Vector2, reach: float, k: float) -> void:
	var dir := (to - at).normalized() if to != at else Vector2.RIGHT
	var ang := dir.angle()
	var al := .35 + .6 * k
	var from := at + dir * (r + 8)
	match form:
		"nova", "aura":
			# ripples spreading from it, as far as the blow will reach
			for i in 3:
				var f := fmod(k * 1.4 + i / 3.0, 1.0)
				_arc(ci, at, lerpf(r + 4, reach, f), 0, TAU, 3, al * (1 - f) * 1.2)
		"trap":
			# a ring closing where you stand
			var q := 62.0 * (1.35 - .6 * k)
			for i in 4: _arc(ci, to, q, i * PI / 2 + k, i * PI / 2 + k + .9, 3, al)
		"lance", "shot":
			# a line drawn out toward you
			var len := lerpf(30, minf(110, reach * .4), k)
			_path(ci, PackedVector2Array([from, from + dir * len]), 2.5, al)
			_head(ci, from + dir * len, dir, 9, al)
		"beam":
			var len := lerpf(30, minf(130, reach * .4), k)
			for s in [-6, 6]: _path(ci, PackedVector2Array([from + dir.orthogonal() * s, from + dir.orthogonal() * s + dir * len]), 2.5, al)
		"wave":
			# a wide front, as wide as the wave
			for i in 2:
				var c := from + dir * (6 + i * 12 + 8 * k)
				var pts := PackedVector2Array()
				for j in 13:
					var u := j / 6.0 - 1
					pts.append(c + dir.orthogonal() * u * 46 - dir * u * u * 12)
				_path(ci, pts, 3, al * (1 - i * .35))
		"chain":
			# a crackling link
			var pts := PackedVector2Array([from])
			var len := lerpf(34, 80, k)
			for j in range(1, 6): pts.append(from + dir * len * j / 5.0 + dir.orthogonal() * (0.0 if j == 5 else 9.0 * (1 if j % 2 else -1)))
			_path(ci, pts, 3, al)
		"orbit":
			for i in 3: _arc(ci, at, r + 14 + 8 * k, i * TAU / 3 + k * 3, i * TAU / 3 + k * 3 + 1.1, 3.5, al)
		"strike", "stab":
			# the sweep of the blow in front of it
			_arc(ci, at, r + 12 + 6 * k, ang - .75, ang + .75, 4, al)
			if form == "stab": _head(ci, from + dir * (20 + 14 * k), dir, 9, al)
		_:
			# an orb: a spark gathering on the side it will leave from, and which way
			var c := from + dir * 4
			ci.draw_circle(c, 9 - 3 * k, Color(C, al * .35), true, -1, true)
			ci.draw_circle(c, 2 + 3.5 * k, Color(C, al), true, -1, true)
			_head(ci, c + dir * (15 + 9 * k), dir, 8, al)

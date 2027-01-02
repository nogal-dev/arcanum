class_name WaterFoes
## The creatures of the water in the Cartographer's art, movement by movement (v0.166, docs/criaturas-nuevas.md). In the Drowned Archive, those
## of ink and paper: the little hermit in its inkwell, the frog of wet paper, the parchment snake, that waits coiled, the quill fish, the
## octopus that reads, and the great hermit, that wears one of the monks' ink tanks. In the marsh and its cave: the living drop, the eel with
## its lights and the blue jellyfish. Sheets in assets/foes/water (tools/carto/water_foes.cjs and .py), read as the Forge's are (ForgeFoes).
## `e.act`: what it is in the middle of ("do", one of its movements), and how long it has been at it. A stun or a freeze before it lands stops it.

const T := 48.0
const INKS := ["inkling", "inklingp", "inklingg"]
const UNDER := Color(.60, .76, .86, .72)
const INK := Color("#241c3c")
const RIM := Color("#a99be0")
## What the green drop spits: [edge, body, glint].
const POND := [Color("#2f4a24"), Color("#6fa052"), Color("#e4f3c8")]

## Off for the tests that compare the fights with the browser's.
static var on := true


static func is_it(e: Enemy) -> bool: return on and WaterFoeData.OUT.has(e.def.id)
static func _grown(e: Enemy) -> float: return WaterFoeData.ELITE if e.tier == "elite" else 1.0
static func big(e: Enemy) -> float: return WaterFoeData.SCALE[e.def.id] * _grown(e)
static func feet(e: Enemy) -> float: return WaterFoeData.FEET[e.def.id] * _grown(e)
static func doing(e: Enemy) -> String: return e.act.get("do", "")
static func _len(e: Enemy, clip: String) -> float: return ForgeFoes.length(e.def.id, clip)
static func _clip(e: Enemy, clip: String) -> Dictionary: return ForgeFoes.book(e.def.id).clips[clip]
## Seconds into a movement when it strikes.
static func strikes(id: String, clip: String) -> float:
	var c: Dictionary = ForgeFoes.book(id).clips[clip]
	return c.strike * c.ms / 1000.0


## As it is made: its pictures are read then, and not in the middle of a fight.
static func born(e: Enemy) -> void:
	e.r = feet(e)
	e.sp = WaterFoeData.PACE[e.def.id]
	e.act = {"do": "", "t": 0.0, "ph": randf() * 2}
	if e.def.id == "inkling": e.act.ink = INKS[randi() % 3]
	if e.def.id == "scrollsnake": e.act.do = "coiled"
	ForgeFoes.pic(_sheet(e))


static func _sheet(e: Enemy) -> String: return e.act.get("ink", e.def.id + e.dress)


# ---------------------------------------------------------------- the water they live in

## Is there water enough for a fish here? (Where nothing has a water of its own, as in the tests' open ground, always.)
static func wet(p: Vector2) -> bool:
	var z := Run.zone
	if Archive.on(z): return Archive.depth(z, p) > WaterFoeData.NEEDS.archive
	if Tide.on(z): return Tide.depth(z, p) > WaterFoeData.NEEDS.marsh
	if Hermit.inside(): return Hermit.depth(p) > WaterFoeData.NEEDS.cave
	return true


static func fish(e: Enemy) -> bool: return WaterFoeData.FISH.has(e.def.id)
static func stranded(e: Enemy) -> bool: return fish(e) and not wet(e.position)


## Where one of these can be put, as near as may be: with room for it, and in the water those that need it.
static func place(kind: String, p: Vector2) -> Vector2:
	if WaterFoeData.FISH.has(kind): return afloat(p)
	if Run.zone == null: return p
	for d in range(0, 480, 24):
		for i in (1 if d == 0 else 16):
			var q := p + Vector2.from_angle(TAU * i / 16) * d
			if not Run.zone.bad_step(q, WaterFoeData.FEET[kind] + 2, 0, true): return q
	return p


## The nearest water to where it was put.
static func afloat(p: Vector2) -> Vector2:
	for d in range(0, 480, 12):
		for i in (1 if d == 0 else 20):
			var q := p + Vector2.from_angle(TAU * i / 20) * d
			if wet(q) and [Vector2(16, 0), Vector2(-16, 0), Vector2(0, 16), Vector2(0, -16)].all(func(o): return wet(q + o)): return q
	return p


## A creature that keeps to the water, about to go somewhere: along the shore, if that way there is none.
static func _keeps(e: Enemy, v: Vector2, dt: float) -> Vector2:
	if v == Vector2.ZERO or not wet(e.position): return v
	for a: float in [0.0, .4, -.4, .8, -.8, 1.2, -1.2]:
		var n := v.rotated(a) * cos(a)
		if wet(e.position + n * dt + n.normalized() * e.r * .7): return n
	return Vector2.ZERO


# ---------------------------------------------------------------- what they do

## Can it begin a blow now?
static func ready(e: Enemy) -> bool:
	if stranded(e): return false
	return doing(e) == ("coiled" if e.def.id == "scrollsnake" else "")


## The great hermit: the claw from close, the ink from afar.
static func which(e: Enemy, d: float) -> int: return e.atk_idx if e.def.id != "inkcrab" or doing(e) != "" else (0 if d < WaterFoeData.NEAR_CLAW * _grown(e) else 1)


static func still(e: Enemy) -> bool: return doing(e) != "" or stranded(e)


## About to throw what it has gathered (which has no mark on the ground).
static func flicks(e: Enemy) -> bool:
	return is_it(e) and WaterFoeData.BLOW.get(e.def.id + ":" + doing(e), {}).has("speed") and not e.act.shot and e.act.t < e.cast_len


static func _move(e: Enemy, a: Dictionary) -> String:
	match e.def.id:
		"inkling": return "pinch"
		"inkcrab": return "pinch" if a.form == "strike" else "flick"
		"penfish", "eelstrike": return "lunge"
		"scrollsnake": return "strike"
		"octoreader": return "cast"
		"jelly": return "sting"
	return "spit"


## Its blow begins.
static func attack(e: Enemy, a: Dictionary, dmg: float, ang: float, whom: Body) -> void:
	var clip := _move(e, a)
	var key: String = e.def.id + ":" + clip
	var b: Dictionary = WaterFoeData.BLOW[key]
	var warn := strikes(e.def.id, clip)
	dmg *= WaterFoeData.HARM.get(key, 1.0)
	e.act.merge({"do": clip, "t": 0.0, "a": a, "dmg": dmg, "whom": whom, "tele": null, "shot": false, "short": e.nat.shrink > Run.time, "fixed": b.get("fixed", 0.0)}, true)
	e.cast_len = warn
	if b.has("speed"): return
	var s := {"x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": 0.0, "w": 0.0, "t": warn + b.get("late", 0.0), "total": warn + b.get("late", 0.0), "el": a.el, "form": a.form, "dmg": dmg, "body": true}
	if b.has("r"): s.merge({"kind": "ring", "r": b.r * _grown(e)}, true)
	else:
		e.act.len = b.len * _grown(e)
		var to: Vector2 = e.position + Vector2.from_angle(ang) * e.act.len
		s.merge({"kind": "line", "x2": to.x, "y2": to.y, "w": b.w * _grown(e)}, true)
	Run.TE.append(s)
	e.act.tele = s


## It can't begin another before it has done with this one.
static func rest(e: Enemy) -> void: e.cd = maxf(e.cd, _len(e, doing(e)) + .2 if doing(e) != "" else 0.0)


## Every frame, before it moves: at what speed it really goes. They go forward as their drawing does, in hops, strokes or steps.
static func walk(e: Enemy, v: Vector2, dt: float) -> Vector2:
	var clip := doing(e)
	if stranded(e): return Vector2.ZERO
	# (never one on top of another)
	if clip == "":
		for o: Enemy in Run.E:
			if o == e or o.hp <= 0 or not is_it(o) or o.storey != e.storey: continue
			var off := e.position - o.position
			var room := (e.r + o.r) * 1.25
			if off.length_squared() < room * room: v += (off.normalized() if off != Vector2.ZERO else Vector2.from_angle(e.get_instance_id() % 7)) * e.sp * (1 - off.length() / room) * 1.5
		v = v.limit_length(e.sp * 1.2)
	if clip != "":
		var c: Dictionary = _clip(e, {"coiled": "idle", "shut": "hide"}.get(clip, clip))
		if not c.has("go") or StoneArt.dazed(e): return Vector2.ZERO
		var q: float = WaterFoeData.QUICK.get(clip, 1.0)
		v = Vector2.from_angle(e.rotation_face) * (_gone(c, (e.act.t + dt) * q) - _gone(c, e.act.t * q)) * T * big(e) / dt
	elif v != Vector2.ZERO:
		var c: Dictionary = _clip(e, "walk")
		var whole: float = c.n * c.ms / 1000.0
		var by: float = dt * v.length() / (c.moves * T * big(e) / whole)
		var ph := fposmod(e.act.ph, whole)
		var far: float = _gone(c, ph + by) - _gone(c, ph)
		if far < 0: far += c.moves
		e.act.ph = ph + by
		v = v.normalized() * far * T * big(e) / dt
	# (it goes up to whom it is after, not over them)
	if e.aggro and clip in ["", "coil", "leave"] and Run.P != null:
		var to: Vector2 = StoneArt._whom(e).position - e.position
		if to.length() < e.r + 26 and v.dot(to) > 0: v = v.slide(to.normalized())
	return _keeps(e, v, dt) if fish(e) else v


## How far a movement has taken it by then, in squares.
static func _gone(c: Dictionary, t: float) -> float:
	var f: float = t * 1000 / c.ms
	if c.loop: f = fposmod(f, c.n)
	var i := mini(int(f), int(c.n) - 1)
	var next: float = c.go[i + 1] if i + 1 < int(c.n) else float(c.moves)
	return lerpf(c.go[i], next, clampf(f - i, 0, 1))


static func step(e: Enemy, dt: float) -> void:
	# (a place's water is only there once its creatures are in)
	if not e.act.has("put"):
		e.act.put = true
		if stranded(e): e.position = afloat(e.position)
	var clip := doing(e)
	if StoneArt.dazed(e):
		if not clip in ["", "hide", "shut", "out", "coiled"]: return drop(e)
	if e.def.id == "scrollsnake" and _snake(e, clip): return
	if clip == "": return
	if clip == "coiled":
		e.act.t += dt
		return
	var was: float = e.act.t
	e.act.t += dt
	var q: float = WaterFoeData.QUICK.get(clip, 1.0)
	match clip:
		"hide": if e.act.t >= _len(e, "hide") / WaterFoeData.HIDES: e.act.do = "shut"
		"shut": if e.act.t >= WaterFoeData.SHUT: e.act.merge({"do": "out", "t": 0.0}, true)
		"out": if e.act.t >= _len(e, "out"): e.act.do = ""
		"coil": if e.act.t >= _len(e, "coil") / q: e.act.merge({"do": "coiled", "t": 0.0}, true)
		"recoil": if e.act.t >= _len(e, "recoil") / q: e.act.merge({"do": "coiled", "t": 0.0}, true)
		"leave": if e.act.t >= _len(e, "leave") / q: e.act.do = ""
		_:
			_aim(e, dt)
			if was < e.cast_len and e.act.t >= e.cast_len: _lands(e)
			if e.act.t >= _len(e, clip):
				e.act.merge({"do": "recoil" if e.def.id == "scrollsnake" else "", "t": 0.0, "tele": null}, true)


## While it gathers itself it turns with you; a moment before it lands, no more.
static func _aim(e: Enemy, dt: float) -> void:
	var left: float = e.cast_len - e.act.t
	if left <= 0: return
	if left > e.act.fixed and is_instance_valid(e.act.whom): e.cast_ang = lerp_angle(e.cast_ang, (e.act.whom.position - e.position).angle(), 1 - exp(-dt * 10))
	var s = e.act.tele
	if s == null: return
	s.merge({"x": e.x, "y": e.y}, true)
	if s.kind == "line":
		var to: Vector2 = e.position + Vector2.from_angle(e.cast_ang) * e.act.len * (NatureData.SHRINK if e.act.short else 1.0)
		s.merge({"x2": to.x, "y2": to.y}, true)


## The moment itself: what flies, leaves; and the octopus's wave goes out.
static func _lands(e: Enemy) -> void:
	var clip := doing(e)
	var b: Dictionary = WaterFoeData.BLOW[e.def.id + ":" + clip]
	if b.has("r"):
		var r: float = e.act.tele.r if e.act.tele != null else b.r
		Run.FX.append({"type": "ripple", "x": e.x, "y": e.y, "t": .5, "life": .5, "c": Color.WHITE, "r": r, "ink": e.def.id == "octoreader", "from": feet(e), "seed": randi() % 50, "tr": {"x": e.x, "y": e.y, "storey": e.storey}})
		if e.def.id == "octoreader": Sound.play("hit_water", e.position)
		return
	if not b.has("speed") or e.act.shot: return
	e.act.shot = true
	e.owes = false
	var a: Dictionary = e.act.a
	var ang := e.cast_ang
	var n: int = int(_clip(e, clip).at) + int(_clip(e, clip).strike)
	var l: Array = ForgeFoes.book(e.def.id).frames[n].get("launch", [0, -10])
	var from := e.position + Vector2(l[0], l[1]).rotated(ang + PI / 2) * big(e)
	var whom: Body = e.act.whom if is_instance_valid(e.act.whom) else Run.P
	var to := (whom.position - from).normalized() if whom.position.distance_to(from) > 24 else Vector2.from_angle(ang)
	# (you may have gone round it since: it only throws forward)
	if absf(to.angle_to(Vector2.from_angle(ang))) > .9: to = Vector2.from_angle(ang)
	var p := Spells.proj({"team": "enemy", "x": from.x, "y": from.y, "vx": to.x * b.speed, "vy": to.y * b.speed, "life": (a.range + 80) / b.speed * (NatureData.SHRINK if e.act.short else 1.0), "el": a.el,
		"form": "orb", "dmg": e.act.dmg, "r": 7.0, "child": true})
	p.who = e.def.id
	p.lv = Storeys.height(e)
	if Storeys.on(): p.storey = e.storey
	if e.def.id != "droplet": p.look = "ink"
	elif e.dress == "_b": p.look = "pond"
	Run.PR.append(p)


## The snake: it slithers stretched out, coils up near you, waits there, and strikes from its coil. True when that was all this frame.
static func _snake(e: Enemy, clip: String) -> bool:
	if not clip in ["", "coiled"] or Run.P == null: return false
	var d := e.position.distance_to(StoneArt._whom(e).position)
	if clip == "":
		var home := Vector2(e.hx, e.hy).distance_to(e.position) < 24
		if (e.aggro and d < WaterFoeData.COILS * _grown(e)) or (not e.aggro and home):
			e.act.merge({"do": "coil", "t": 0.0}, true)
			return true
	elif (e.aggro and (d > WaterFoeData.LEAVES * _grown(e) or (d > WaterFoeData.COILS * _grown(e) and e.act.t > WaterFoeData.WAITS))) or (not e.aggro and Vector2(e.hx, e.hy).distance_to(e.position) > 60):
		e.act.merge({"do": "leave", "t": 0.0}, true)
		return true
	return false


## What it was about to do goes with it.
static func drop(e: Enemy) -> void:
	if e.act.get("tele") != null and e.act.t < e.cast_len: Run.TE = Run.TE.filter(func(q): return not is_same(q, e.act.tele))
	if doing(e) in ["", "hide", "shut", "out", "coiled"]: return
	e.act.merge({"do": "coiled" if e.def.id == "scrollsnake" and doing(e) in ["strike", "recoil", "coiled"] else "", "t": 0.0, "tele": null}, true)
	if e.hp > 0: e.cd = .9


# ---------------------------------------------------------------- the little hermit's inkwell

static func shut(e: Enemy) -> bool: return is_it(e) and doing(e) in ["hide", "shut"]


## Something hurt it: the first time, in it goes.
static func stung(e: Enemy) -> void:
	if not is_it(e) or e.def.id != "inkling" or e.hp <= 0 or e.act.get("hid", false): return
	drop(e)
	e.act.merge({"do": "hide", "t": 0.0, "hid": true}, true)
	e.st.fire = 0.0
	e.cd = maxf(e.cd, WaterFoeData.SHUT + _len(e, "out") + .2)


## Your magic on a shut inkwell: it rings, and nothing more.
static func knock(e: Enemy) -> void:
	if Run.time - e.act.get("tock", -9.0) < .25: return
	e.act.tock = Run.time
	Run.txt(e.x, e.y - e.r - 10, WaterFoeData.WORD, "#cfd6e6")


# ---------------------------------------------------------------- how they look

static func now(e: Enemy) -> int:
	var id: String = e.def.id
	var t: float = e.act.t
	var clip := doing(e)
	if stranded(e) and id == "penfish": return ForgeFoes.at(id, "flop", Run.time + e.hx)
	match clip:
		"": pass
		"coiled": return ForgeFoes.at(id, "idle", 0.0 if StoneArt.dazed(e) else Run.time + e.hx)
		"hide": return ForgeFoes.at(id, "hide", t * WaterFoeData.HIDES)
		"shut": return ForgeFoes.at(id, "hide", 99.0)
		_: return ForgeFoes.at(id, clip, t * WaterFoeData.QUICK.get(clip, 1.0))
	if StoneArt.dazed(e): return ForgeFoes.at(id, "idle", 0)
	if e.velocity.length() < 1 and Run.time - e.act.get("went", -9.0) > .5: return ForgeFoes.at(id, "walk" if id == "scrollsnake" else "idle", e.act.ph if id == "scrollsnake" else Run.time + e.hx)
	if e.velocity.length() >= 1: e.act.went = Run.time
	return ForgeFoes.at(id, "walk", e.act.ph)


static func draw_it(e: Enemy) -> void:
	_face(e)
	var up := Vector2(-4, -26) * Artifacts.lift(e)
	var z := Run.zone
	# (those that walk on the bottom are seen through the water)
	var under: bool = not fish(e) and e.def.id != "droplet" and Archive.on(z) and Archive.deep(z, e.position)
	if under: e.modulate = UNDER
	elif e.modulate == UNDER: e.modulate = Color.WHITE
	ForgeFoes.paint(e, e.def.id, now(e), up, e.rotation_face + Traps.spin(e) + PI / 2, Vector2.ONE * big(e), _sheet(e))


static func _face(e: Enemy) -> void:
	if StoneArt.dazed(e) or stranded(e): return
	var clip := doing(e)
	var to := e.rotation_face
	if clip in ["hide", "shut", "out", "coil", "leave"]:
		if clip == "leave" and e.act.t < .6: to = ((StoneArt._whom(e).position if e.aggro and Run.P != null else Vector2(e.hx, e.hy)) - e.position).angle()
	elif not clip in ["", "coiled", "recoil"]: to = e.cast_ang if e.act.t < e.cast_len else e.rotation_face
	elif e.velocity.length() > 5 and clip == "": to = e.velocity.angle()
	elif e.aggro and Run.P != null: to = (StoneArt._whom(e).position - e.position).angle()
	e.rotation_face = lerp_angle(e.rotation_face, to, 1 - exp(-e.get_process_delta_time() * (12 if clip != "" else 7)))


## A drop of ink in the air: dark, with a pale edge so that it is seen in the dark, and two that come off behind.
static func ink(ci: CanvasItem, at: Vector2, r: float, v: Vector2, tint := [RIM, INK, Color("#e9e3ff")]) -> void:
	var d := v.normalized()
	var n := d.orthogonal()
	var wob := sin(Run.time * 22) * .8
	for q: Array in [[r + 1.8, tint[0]], [r, tint[1]]]:
		var k: float = q[0]
		ci.draw_colored_polygon(PackedVector2Array([at + n * k * .92, at - d * (k * 2.5 + wob), at - n * k * .92]), q[1])
		ci.draw_circle(at, k, q[1], true, -1, true)
		for i in 2: ci.draw_circle(at - d * (r * 3.1 + i * 7) + n * sin(Run.time * 17 + i * 2.2) * 2.4, k * (.42 - i * .12), q[1], true, -1, true)
	ci.draw_circle(at + Vector2(-.32, -.36) * r, r * .27, tint[2], true, -1, true)


## Where it burst.
static func splash(at: Vector2) -> void:
	Run.FX.append({"type": "blot", "x": at.x, "y": at.y, "t": 1.6, "life": 1.6, "c": Color.WHITE, "seed": randi() % 50, "tr": {"x": at.x, "y": at.y, "storey": Run.P.storey if Run.P != null else 0}})


static func blot(ci: CanvasItem, f: Dictionary) -> void:
	var age: float = f.life - f.t
	var k := 1 - pow(1 - clampf(age / .14, 0, 1), 2)
	var a := clampf(f.t / .7, 0, 1)
	var c := Vector2(f.x, f.y)
	for pass_ in 2:
		var col := Color(RIM, a * .8) if pass_ == 0 else Color(INK, a)
		var more := 1.5 if pass_ == 0 else 0.0
		ci.draw_circle(c, 9 * k + more, col, true, -1, true)
		for i in 9:
			var ang := i * TAU / 9 + OrbFX.rnd(f.seed + i) * .5
			var far := (10 + 10 * OrbFX.rnd(f.seed * 3 + i)) * k
			var r := 2.0 + 2.6 * OrbFX.rnd(f.seed * 7 + i)
			ci.draw_line(c, c + Vector2.from_angle(ang) * far, col, r + more * 1.4, true)
			ci.draw_circle(c + Vector2.from_angle(ang) * far, r + more, col, true, -1, true)


## A wave all round: the octopus's, of ink; the jellyfish's, only what its arms stir.
static func ripple(ci: CanvasItem, f: Dictionary) -> void:
	var x: float = 1 - f.t / f.life
	var c := Vector2(f.x, f.y)
	var a := 1 - smoothstep(.55, 1.0, x)
	var out: float = lerpf(f.from, f.r, 1 - pow(1 - minf(x / .6, 1), 2))
	var thick: float = (26.0 if f.ink else 9.0) * (1 - x * .75)
	var body := INK if f.ink else Color("#2f7fc4")
	var edge := RIM if f.ink else Color("#c9f0ff")
	var n := 72
	for q: Array in [[thick + 5, Color(edge, a)], [thick, Color(body, a * .95)]]:
		var pts := PackedVector2Array()
		for i in n + 1:
			var ang := TAU * i / n
			var wob := sin(ang * 9 + f.seed) * 3.0 + sin(ang * 5 - f.seed * 2) * 3.5 if f.ink else sin(ang * 12 + f.seed) * 1.6
			pts.append(c + Vector2.from_angle(ang) * maxf(4, out - thick / 2 + wob * minf(1, out / 80)))
		ci.draw_polyline(pts, q[1], q[0], true)
	if not f.ink: return
	for i in 20:
		var ang: float = i * TAU / 20 + OrbFX.rnd(f.seed + i) * .3
		var p := c + Vector2.from_angle(ang) * (out + 2 + 11 * OrbFX.rnd(f.seed * 5 + i) * x)
		var r := (2.2 + 2.6 * OrbFX.rnd(f.seed * 9 + i)) * (1 - x * .5)
		ci.draw_circle(p, r + 1.4, Color(edge, a), true, -1, true)
		ci.draw_circle(p, r, Color(body, a), true, -1, true)

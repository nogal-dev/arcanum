class_name ForgeGolem
## The anvil golem (v0.164): slow, and with a crucible on a chain in each hand. From afar it swings one round and throws you the fire in it;
## close up it spins with both, and bursts when it can't go any faster. The crucibles are real weights: each is dragged by its chain, rubs on
## the floor, is pushed aside by its body and by you, and knocks on walls. (The rules are the Cartographer's: 12zzz4-forge-golem-sim.ts.)
## Its body comes in pictures, without them. `e.act`: do, t, th (how far it has turned), side, C and V (where each crucible is in the world,
## and how fast it goes), ...

const T := 48.0
const ID := "forgegolem"


static func begin(e: Enemy, what: String, a: Dictionary, dmg: float, whom: Body) -> void:
	Dress.strikes(e)
	_ready(e)
	e.act.merge({"do": what, "t": 0.0, "th": 0.0, "a": a, "dmg": dmg, "whom": whom, "shot": false, "hurt": false, "tele": null, "side": 1.0 if Run.rand() < .5 else -1.0}, true)
	e.act.throws = 0 if what == "spin" else e.act.get("throws", 0) + 1


static func lasts(e: Enemy) -> float: return ForgeFoeData.THROW.end if e.act.do == "throw" else _spin_end()
static func _spin_stops() -> float: return ForgeFoeData.SPIN.turn + ForgeFoeData.SPIN.ramp + ForgeFoeData.SPIN.hold + ForgeFoeData.SPIN.stop
static func _spin_end() -> float: return _spin_stops() + ForgeFoeData.SPIN.rest + ForgeFoeData.SPIN.home


## Which of its two attacks comes next: a couple from afar, then it comes for you; and close up, always the spin.
static func which(e: Enemy, d: float) -> int: return 1 if d < ForgeFoeData.NEAR or e.act.get("throws", 0) >= ForgeFoeData.THROWS else 0


static func _ready(e: Enemy) -> void:
	if e.act.has("C"): return
	var k := T * StoneArt.big(e)
	var turn := e.rotation_face + PI / 2
	e.act.merge({"do": "", "t": 0.0, "th": 0.0, "ph": 0.0, "side": 1.0, "V": [Vector2.ZERO, Vector2.ZERO], "past": [[], []],
		"C": [e.position + (Vector2(-.43, .54) * k).rotated(turn), e.position + (Vector2(.42, .57) * k).rotated(turn)], "tip": [0.0, 0.0]})


static func _turn(e: Enemy) -> float: return e.rotation_face + PI / 2 + e.act.th


## How fast it goes round: slowly, then more and more, full speed for a moment, and it digs its heels in. TURNS whole turns.
static func _whirl(t: float) -> float:
	var top: float = TAU * ForgeFoeData.TURNS / (ForgeFoeData.SPIN.ramp / 2.6 + ForgeFoeData.SPIN.hold + ForgeFoeData.SPIN.stop / 2)
	var u: float = t - ForgeFoeData.SPIN.turn
	if u < 0: return 0.0
	if u < ForgeFoeData.SPIN.ramp: return top * pow(u / ForgeFoeData.SPIN.ramp, 1.6)
	u -= ForgeFoeData.SPIN.ramp
	if u < ForgeFoeData.SPIN.hold: return top
	u -= ForgeFoeData.SPIN.hold
	return top * (1 - u / ForgeFoeData.SPIN.stop) if u < ForgeFoeData.SPIN.stop else 0.0


## [picture, the other way round]
static func now(e: Enemy) -> Array:
	var t: float = e.act.t
	match e.act.do:
		"throw": return [ForgeFoes.at(ID, "throwR", t), e.act.side < 0]
		"spin":
			var home: float = t - _spin_stops() - ForgeFoeData.SPIN.rest
			return [ForgeFoes.at(ID, "spinR", t if home < 0 else maxf(0, .84 * (1 - home / ForgeFoeData.SPIN.home))), false]
	return [ForgeFoes.stands(e), false]


## Where its two hands are: left and right, in the world.
static func hands(e: Enemy) -> Array:
	var q := now(e)
	var h: Array = ForgeFoes.book(ID).frames[q[0]].hands
	var l := Vector2(h[0][0], h[0][1])
	var r := Vector2(h[1][0], h[1][1])
	if q[1]:
		var was := l
		l = Vector2(-r.x, r.y)
		r = Vector2(-was.x, was.y)
	var turn := _turn(e)
	return [l, r].map(func(v: Vector2) -> Vector2: return e.position + (v * StoneArt.big(e)).rotated(turn))


static func step(e: Enemy, dt: float) -> void:
	_ready(e)
	var w := e.act
	if e.frozen > 0: return
	if e.stun > 0 and w.do != "": stop(e)
	w.ph += dt * clampf(e.velocity.length() / 26.0 / StoneArt.big(e), .4, 1.7)
	# it turns slowly: it is big
	if e.stun <= 0 and w.do != "spin" and not (w.do == "throw" and w.t > ForgeFoeData.THROW.rel):
		var to := e.rotation_face
		if e.aggro and Run.P != null: to = (StoneArt._whom(e).position - e.position).angle()
		elif e.velocity.length() > 5: to = e.velocity.angle()
		e.rotation_face = lerp_angle(e.rotation_face, to, 1 - exp(-dt * 4))
	if w.do != "": w.t += dt
	if w.do == "spin":
		w.th += _whirl(w.t) * w.side * dt
		if w.tele == null and w.t >= ForgeFoeData.BURST_AT - ForgeFoeData.WARN:
			w.tele = {"kind": "ring", "x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": ForgeFoeData.BURST_R, "w": 0.0, "t": ForgeFoeData.WARN, "total": ForgeFoeData.WARN, "el": w.a.el, "form": "nova", "dmg": w.dmg * 1.3}
			_say(e, w.tele)
			Run.TE.append(w.tele)
		if w.tele != null: w.tele.merge({"x": e.x, "y": e.y}, true)
		if w.t >= ForgeFoeData.BURST_AT and not w.shot:
			w.shot = true
			ForgeFoes.blast(e.position, w.tele.r)
	if w.do != "" and w.t >= lasts(e):
		w.do = ""
		w.th = 0.0
	_weights(e, dt)


static func _say(e: Enemy, x: Dictionary) -> void:
	x.who = ID
	x.lv = Storeys.height(e)
	if Storeys.on(): x.storey = e.storey
	Natures.shorten(e, x)


## Stunned in the middle of it: its arms fall, and so does all it had gathered.
static func stop(e: Enemy) -> void:
	e.rotation_face += e.act.th
	e.act.th = 0.0
	if e.act.tele != null: Run.TE = Run.TE.filter(func(q): return not is_same(q, e.act.tele))
	e.act.do = ""
	e.cd = maxf(e.cd - (lasts(e) - e.act.t), 1.2)


## The two crucibles, moved a little at a time.
static func _weights(e: Enemy, dt: float) -> void:
	var w := e.act
	var k := T * StoneArt.big(e)
	var H := hands(e)
	var was: Array = w.get("H", H)
	w.H = H
	var old: Array = w.C.duplicate()
	var stopping: bool = w.do == "spin" and w.t > _spin_stops()
	for i in 2:
		if w.C[i].distance_to(H[i]) > k * 2.5:      # (it was carried off somewhere else)
			w.C[i] = H[i] + Vector2(0, .4 * k)
			w.V[i] = Vector2.ZERO
			old[i] = w.C[i]
	var n := maxi(1, ceili(dt * 240))
	var h := dt / n
	for s in n:
		for i in 2:
			var hand: Vector2 = was[i].lerp(H[i], float(s + 1) / n)
			var v: Vector2 = w.V[i]
			var fast := v.length() / k
			var rub: float = (ForgeFoeData.RUB_STOP if stopping else ForgeFoeData.RUB_AIR) if fast > ForgeFoeData.FLYING else ForgeFoeData.RUB_FLOOR
			v = v.move_toward(Vector2.ZERO, rub * k * h)
			var from: Vector2 = w.C[i]
			var p := from + v * h
			var d := p - hand
			if d.length() > ForgeFoeData.CHAIN * k: p = hand + d.normalized() * ForgeFoeData.CHAIN * k
			elif d.length() < ForgeFoeData.SLACK * k and d != Vector2.ZERO: p = hand + d.normalized() * ForgeFoeData.SLACK * k
			var o := p - e.position
			if o.length() < ForgeFoeData.BODY * k and o != Vector2.ZERO: p = e.position + o.normalized() * ForgeFoeData.BODY * k
			w.V[i] = ((p - from) / h).limit_length(k * 14)
			w.C[i] = p
		var gap: Vector2 = w.C[1] - w.C[0]
		if gap.length() < ForgeFoeData.APART * k and gap != Vector2.ZERO:
			var m := gap.normalized() * (ForgeFoeData.APART * k - gap.length()) / 2
			w.C[0] -= m
			w.C[1] += m
	for i in 2:
		var fast: float = w.V[i].length() / k
		# against a wall it knocks and comes back (unless the chain has nothing more to give)
		if Run.zone.blocks_magic(w.C[i], ForgeFoeData.POT_R * k, e.storey) and old[i].distance_to(H[i]) < ForgeFoeData.CHAIN * k * 1.35:
			if fast > 2.5:
				Run.ring(w.C[i].x, w.C[i].y, 12, Color("#ffb347"), .2)
				Sound.play("clank", w.C[i])
			w.C[i] = old[i]
			w.V[i] *= -.3
		w.past[i].push_front(w.C[i] - e.position)
		if w.past[i].size() > 9: w.past[i].pop_back()
		w.tip[i] = maxf(0, w.tip[i] - dt)
		_touches(e, i, fast, k)
	if w.do == "throw" and not w.shot and w.t > ForgeFoeData.THROW.back: _throws(e, k)


## You: when it is spinning, one blow in each spin and a good shove; at rest, you push it out of your way.
static func _touches(e: Enemy, i: int, fast: float, k: float) -> void:
	var P := Run.P
	var w := e.act
	var c: Vector2 = w.C[i]
	if P == null or P.hp <= 0 or not Storeys.together(e, P) or not Hits.you_touch(c.x, c.y, ForgeFoeData.POT_R * k): return
	if w.do != "spin" or fast < ForgeFoeData.HURTS:
		var off := c - P.position
		w.C[i] += (off.normalized() if off != Vector2.ZERO else Vector2.RIGHT) * minf(2.5, maxf(0, P.r + ForgeFoeData.POT_R * k - off.length()))
		return
	if w.hurt: return
	var from := {"x": c.x, "y": c.y}
	_say(e, from)
	if P.iframes <= 0: w.hurt = true
	if Run.shield_faces(c.x, c.y): Combat.blocked(w.a.el, "nova", ID, {"x": c.x, "y": c.y, "by": e, "body": true})
	else:
		if P.iframes <= 0:
			var way: Vector2 = (w.V[i].normalized() + (P.position - e.position).normalized()).normalized() * ForgeFoeData.SHOVE
			P.kx += way.x
			P.ky += way.y
		Combat.hit_player(w.dmg * ForgeFoeData.TOUCH, w.a.el, "nova", from)


## The fire leaves the crucible as it crosses in front.
static func _throws(e: Enemy, k: float) -> void:
	var w := e.act
	var i := 1 if w.side > 0 else 0
	var at: Vector2 = ((w.C[i] - e.position) / k).rotated(-_turn(e))
	if not (at.y < -.4 and at.x * w.side <= .06) and w.t < ForgeFoeData.THROW.late: return
	w.shot = true
	w.tip[i] = .5
	var P: Body = w.whom if is_instance_valid(w.whom) else Run.P
	var d: Vector2 = P.position - w.C[i]
	d = d.normalized() if d.length() > 30 else Vector2.from_angle(e.rotation_face)
	var sp: float = 260.0 * (1 + MagicData.EL_SPEED[w.a.el])
	var shot := Spells.proj({"team": "enemy", "x": w.C[i].x, "y": w.C[i].y, "vx": d.x * sp, "vy": d.y * sp, "life": (w.a.range + 80) / sp, "el": w.a.el, "form": "orb", "dmg": w.dmg, "r": ForgeFoeData.BALL_R * StoneArt.big(e), "child": true})
	_say(e, shot)
	Run.PR.append(shot)
	e.cast_at = Run.time


# ---------------------------------------------------------------- how it looks

static func draw_it(e: Enemy) -> void:
	_ready(e)
	var w := e.act
	var big := StoneArt.big(e)
	var up := Vector2(-4, -26) * Artifacts.lift(e)
	var H := hands(e)
	var flying := [w.V[0].length() > ForgeFoeData.FLYING * T * big * 1.6, w.V[1].length() > ForgeFoeData.FLYING * T * big * 1.6]
	for i in 2:
		_streak(e, i, up, big)
		if not flying[i]: _crucible(e, i, H[i], up, big)
	var q := now(e)
	ForgeFoes.paint(e, ID, q[0], up, _turn(e) + Traps.spin(e), Vector2(-big if q[1] else big, big))
	for i in 2: if flying[i]: _crucible(e, i, H[i], up, big)


## The fire it draws in the air as it goes round, thinner the older.
static func _streak(e: Enemy, i: int, up: Vector2, big: float) -> void:
	var fast: float = e.act.V[i].length() / (T * big)
	var past: Array = e.act.past[i]
	if fast < 2.6 or past.size() < 4: return
	var full := clampf((fast - 2.6) / 3, .25, 1)
	for c: Array in [[7.0, Color("#c8401c", .55)], [4.6, Color("#f08a2c", .8)], [2.2, Color("#ffd98a", .9)]]:
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		for j in past.size():
			var d: Vector2 = past[maxi(0, j - 1)] - past[mini(past.size() - 1, j + 1)]
			if d.length() < .5: continue
			var o: Vector2 = d.normalized().orthogonal() * c[0] * big * full * (1 - float(j) / (past.size() - 1))
			a.append(up + past[j] + o)
			b.append(up + past[j] - o)
		for j in a.size() - 1:
			e.draw_primitive(PackedVector2Array([a[j], a[j + 1], b[j + 1], b[j]]), PackedColorArray([c[1], c[1], c[1], c[1]]), PackedVector2Array())


static func _crucible(e: Enemy, i: int, hand: Vector2, up: Vector2, big: float) -> void:
	var k := T / ForgeFoes.px(ID) * big
	var tint := StoneArt.COLD if e.frozen > 0 else Color.WHITE
	var a: Vector2 = hand - e.position + up
	var b: Vector2 = e.act.C[i] - e.position + up
	var d := b - a
	var turn := d.angle()
	Shade.oval(e, b + Vector2(3, 5) * big, 6.4 * big)
	# its chain, link after link, flat and on edge
	var n := maxi(2, roundi((d.length() - 6 * big) / (3.5 * big)))
	for j in n:
		var t := ForgeFoes.pic("linkSide" if j % 2 else "link")
		e.draw_set_transform(a + d.normalized() * (j + .5) * (d.length() - 6 * big) / n, turn, Vector2.ONE * k)
		e.draw_texture(t, -t.get_size() / 2, tint)
	var fast: float = e.act.V[i].length() / (T * big)
	var k2 := 0 if e.act.tip[i] > 0 else (1 if fast > 2.2 else 2)
	var pot := ForgeFoes.pic((["clayPouring", "clayLeaning", "clayCrucible"] if e.dress == "_b" else ["pouring", "leaning", "crucible"])[k2])
	e.draw_set_transform(b, turn - PI / 2, Vector2.ONE * k)
	e.draw_texture(pot, -pot.get_size() / 2, tint)
	e.draw_set_transform(Vector2.ZERO)

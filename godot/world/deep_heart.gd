class_name DeepHeart
extends Node2D
## The Stoneheart's fight (v0.90), in its hall under Stoneheart Deep's slab (zone deepboss). Its armour takes three
## quarters of every hit unless it is stunned or frozen; what breaks it wide open is the roof its own stomps crack, or
## the slab, once, if its four hooks go while it stands below. Near the end it calls stones to mend itself.
## Creatures moves it and casts for it; this holds the rest. Numbers and words are in HeartData.

## The fight: e (the Stoneheart), wide, stomp, marks, piles, hooks, drop, call, stones...
static var w := {}


static func T(s: String) -> String: return TranslationServer.translate(s)
static func on(zone: Zone) -> bool: return zone != null and zone.def.has("heart")
static func at(v) -> Vector2: return Vector2(v[0], v[1]) * HeartData.T
static func middle() -> Vector2: return at(HeartData.MIDDLE)
static func slab() -> Rect2: return Rect2(at(HeartData.SLAB), Vector2(HeartData.SLAB[2], HeartData.SLAB[3]) * HeartData.T)
static func alive() -> bool: return w.get("e") != null and is_instance_valid(w.e) and w.e.hp > 0
static func is_it(e: Body) -> bool: return e is Enemy and w.get("e") != null and is_instance_valid(w.e) and w.e == e
## Its armour is open: stunned or frozen for a moment, or broken.
static func open(e: Enemy) -> bool: return w.wide > 0 or e.stun > 0 or e.frozen > 0 or e.st.earth > 0


static func build(zone: Zone) -> void:
	w = {"e": null, "wide": 0.0, "stomp": 5.0, "raise": 0.0, "marks": [], "piles": [], "hooks": [], "left": 4, "drop": -1.0, "fell": false, "lean": 0.0, "call": {}, "rest": 0.0,
		"stones": [], "fury": false, "dead": false, "beat": 0.0, "age": 9.0, "said": {}, "dust": []}
	for p in HeartData.HOOKS: zone.map.circles.append([p[0] * HeartData.T, p[1] * HeartData.T, .5 * HeartData.T, Zone.LOW])
	var view := DeepHeart.new()
	view.name = "DeepHeart"
	view.z_index = -9
	zone.add_child(view)
	var over := Over.new()
	over.z_index = 5
	zone.add_child(over)


static func lay(world: GameWorld, zone: Zone) -> void:
	if not on(zone): return
	for i in 4: w.hooks.append({"e": Spire._stand_in(world, at(HeartData.HOOKS[i]), .8, "hook%d" % i), "c": 0.0, "held": 0.0, "last": -9.0, "shake": 0.0})
	for e: Enemy in Run.E:
		if e.def.id != "stoneheart": continue
		w.e = e
		e.def = e.def.duplicate(true)
		e.def.attacks = HeartData.ATTACKS
		e.r = HeartData.R
		for c in e.get_children():
			if c is CollisionShape2D: c.shape.radius = HeartData.R
	# (it was brought down since you loaded the game: its hall lies still)
	if w.e == null: w.dead = true


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("hook") or e.trouble == "mendstone"


static func hit(e: Enemy, _el: String, form := "") -> void:
	if e.trouble == "mendstone":
		for s in w.stones:
			if s.e == e: _break(s)
		return
	var h: Dictionary = w.hooks[int(e.trouble.substr(4))]
	h.shake = 1.0
	if Deep._strike(h, form in SpireData.HELD_FORMS, SpireData.IMPULSE.get(form, .6)) >= HeartData.HOOK_NEED: _unhook(h)


static func _gone(e: Enemy) -> void:
	e.no_death = true
	e.hp = 0.0


static func _puff(p: Vector2, r: float, n: int) -> void:
	for i in n:
		var a := Run.rand() * TAU
		w.dust.append({"p": p + Vector2.from_angle(a) * r * .4 * Run.rand(), "v": Vector2.from_angle(a) * r * .5, "r": r * (.35 + .3 * Run.rand()), "t": 1.4, "total": 1.4})


static func _once(what: String, line: String) -> void:
	if w.said.has(what): return
	w.said[what] = true
	Run.toast(T(line), Color("#e8d9c0"))


# ---------------------------------------------------------------- the fight

static func update(world: GameWorld, dt: float) -> void:
	if not on(world.zone) or w.hooks.is_empty(): return
	var P := world.player
	for d in w.dust: d.t -= dt
	w.dust = w.dust.filter(func(d: Dictionary) -> bool: return d.t > 0)
	_slab(P, dt)
	_marks(P, dt)
	w.age += dt
	if w.dead: return
	if not alive():
		w.dead = true
		for s in w.stones.duplicate(): _break(s)
		w.marks = []
		w.call = {}
		Run.toast(T(HeartData.STILL), Color("#ffb070"))
		return
	var e: Enemy = w.e
	w.beat -= dt
	if w.beat <= 0:
		w.beat = HeartData.BEAT[1 if w.fury else 0]
		w.age = 0.0
		Sound.play("heart", e.position)
	var was: float = w.wide
	w.wide = maxf(0, w.wide - dt)
	if was > 0 and w.wide <= 0: Sound.play("latch", e.position)
	if not e.aggro: return
	_once("woke", HeartData.WOKE)
	if not w.fury and e.hp < e.max * HeartData.FURY:
		w.fury = true
		w.rest = 1.0
		Run.shake = maxf(Run.shake, .8)
	if not w.call.is_empty(): return _calling(P, dt)
	e.sp = HeartData.PACE_FURY if w.fury else HeartData.PACE
	if w.fury and w.wide <= 0:
		w.rest -= dt
		if w.rest <= 0 and w.raise <= 0 and e.stun <= 0 and e.frozen <= 0:
			w.call = {"t": 0.0, "sent": 0, "came": 0, "pulse": 1.2, "there": false}
			Run.toast(T(HeartData.CALLS), Color("#ffb070"))
			return
	_stomp(P, dt)


## Broken open, by the roof, the slab or its own hunger.
static func _wide(secs: float) -> void:
	var e: Enemy = w.e
	w.wide = maxf(w.wide, secs)
	w.raise = 0.0
	# (the stun is the fight's own reward: its resistance doesn't shorten it)
	e.stun = maxf(e.stun, HeartData.WIDE_STUN)
	Run.TE = Run.TE.filter(func(t: Dictionary) -> bool: return not t.get("heart", false))
	Run.txt(e.x, e.y - e.r - 34, T(HeartData.OPEN), "#ffb070", true)
	for q in 3: Run.ring(e.x, e.y, 70 + 40 * q, "#ffb070", .5 + .15 * q)


static func _quake(r: float, warn: float, dmg: float) -> void:
	Run.TE.append({"kind": "ring", "x": w.e.x, "y": w.e.y, "x2": 0.0, "y2": 0.0, "r": r, "w": 0.0, "t": warn, "total": warn, "el": "earth", "form": "nova", "dmg": w.e.dmg * dmg, "heart": true, "who": "stoneheart"})


static func _stomp(P: Player, dt: float) -> void:
	var e: Enemy = w.e
	if w.raise > 0:
		if e.stun > 0 or e.frozen > 0:
			w.raise = 0.0
			Run.TE = Run.TE.filter(func(t: Dictionary) -> bool: return not t.get("heart", false))
			return
		w.raise -= dt
		e.sp = 0
		e.cd = maxf(e.cd, .5)
		if w.raise > 0: return
		Sound.play("hit_earth", e.position)
		Run.shake = maxf(Run.shake, .6)
		_puff(e.position, 110, 7)
		# the roof cracks on the way from it to you; furious, over you as well
		var to := P.position - e.position
		var n := to.normalized()
		_mark(e.position + n * minf(to.length() * .6, HeartData.ROOF.ahead) + n.orthogonal() * (Run.rand() * 2 - 1) * HeartData.ROOF.aside)
		if w.fury: _mark(P.position)
		return
	w.stomp -= dt
	if w.stomp > 0 or e.stun > 0 or e.frozen > 0 or w.wide > 0: return
	w.stomp = HeartData.STOMP.fury if w.fury else HeartData.STOMP.every
	w.raise = HeartData.STOMP.warn
	_quake(HeartData.STOMP.r, HeartData.STOMP.warn, HeartData.STOMP.dmg)


static func _mark(p: Vector2) -> void:
	var c := middle()
	p = c + (p - c).limit_length(HeartData.ROOM * HeartData.T)
	w.marks.append({"p": p, "t": HeartData.ROOF.secs, "total": HeartData.ROOF.secs, "seed": Run.rand() * 90})


static func _marks(P: Player, dt: float) -> void:
	var R: Dictionary = HeartData.ROOF
	for m in w.marks:
		m.t -= dt
		if m.t > 0: continue
		_land(m.p, func(b: Body) -> bool: return b.position.distance_to(m.p) < R.r + b.r * .4, R, P)
		_puff(m.p, R.r, 9)
		w.piles.append({"p": m.p, "seed": m.seed})
		if w.piles.size() > 12: w.piles.pop_front()
	w.marks = w.marks.filter(func(m: Dictionary) -> bool: return m.t > 0)


## Something heavy comes down on whoever is under it. True if the Stoneheart was.
static func _land(p: Vector2, under: Callable, n: Dictionary, P: Player) -> bool:
	Sound.play("hit_earth", p)
	Run.shake = maxf(Run.shake, .8)
	var got := false
	for b: Body in [P] + Run.E.duplicate():
		if b.hp <= 0 or (b is Enemy and b.trouble != "") or not under.call(b): continue
		if b == P:
			if P.iframes > 0: continue
			Combat.deal(P, P.max * n.you, Color("#ff8080"), false)
			P.stun = maxf(P.stun, .35)
		elif is_it(b):
			got = true
			Combat.deal(b, b.max * n.hurt, Color("#ffd76a"), false)
			if b.hp > 0: _wide(n.open)
		else: Combat.deal(b, b.max * n.foe, Color("#c8b89a"), false)
	return got


static func _slab(P: Player, dt: float) -> void:
	for h in w.hooks:
		h.shake = maxf(0, h.shake - dt * 3)
		if h.e == null: continue
		h.held = maxf(0, h.held - dt)
		if h.held > 0:
			h.c += SpireData.HELD * dt
			if h.c >= HeartData.HOOK_NEED: _unhook(h)
		if h.e != null and P.position.distance_to(h.e.position) < 130: _once("hook", HeartData.HOOK_SAY)
	w.lean = move_toward(w.lean, (4 - w.left) / 3.0, dt * .8)
	if w.drop < 0 or w.fell: return
	w.drop += dt
	if w.drop < HeartData.DROP.secs: return
	w.fell = true
	_puff(middle(), 260, 22)
	Run.shake = maxf(Run.shake, 1.2)
	var got := _land(middle(), func(b: Body) -> bool: return slab().has_point(b.position), HeartData.DROP, P)
	# (it lands on what it was calling, too)
	if got: _hush()
	elif alive(): Run.toast(T(HeartData.MISSED), Color("#c9b08a"))


static func _unhook(h: Dictionary) -> void:
	if h.e == null: return
	_gone(h.e)
	h.e = null
	w.left -= 1
	Sound.play("grille", middle())
	Run.shake = maxf(Run.shake, .4)
	if w.left > 0: Run.toast(T(HeartData.HOOK_OFF), Color("#e8d9c0"))
	else:
		w.drop = 0.0
		Run.toast(T(HeartData.LAST_HOOK), Color("#ffb070"))


# ---------------------------------------------------------------- the end: it calls the stones

static func _calling(P: Player, dt: float) -> void:
	var e: Enemy = w.e
	var c: Dictionary = w.call
	var C: Dictionary = HeartData.CALL
	e.sp = 0
	e.cd = maxf(e.cd, 1.0)
	if not c.there:
		if e.stun > 0 or e.frozen > 0: return
		e.position = e.position.move_toward(middle(), 190 * dt)
		c.there = e.position.distance_to(middle()) < 3
		return
	c.t += dt
	# rings from its heart keep you off it, but it doesn't move
	c.pulse -= dt
	if c.pulse <= 0 and e.stun <= 0 and e.frozen <= 0:
		c.pulse = C.pulse
		_quake(C.r, 1.0, C.dmg)
	if c.sent < C.stones and c.t > c.sent * C.gap: _send(c)
	for s in w.stones.duplicate():
		s.age += dt
		if s.age < .6: continue
		s.e.position = s.e.position.move_toward(e.position, C.pace * dt)
		if s.e.position.distance_to(e.position) < e.r + 8:
			c.came += 1
			e.hp = minf(e.max, e.hp + e.max * C.heal)
			Run.ring(e.x, e.y, 80, "#c99a66", .4)
			Sound.play("hit_steel", e.position)
			_break(s, false)
	if c.sent < C.stones or not w.stones.is_empty(): return
	var fed: bool = c.came >= C.enough
	_hush()
	if fed: Run.toast(T(HeartData.WHOLE), Color("#c99a66"))
	else:
		_wide(C.open)
		Run.toast(T(HeartData.STARVED), Color("#ffb070"))


## Whatever it was calling lies still, and it needs a while before it can call again.
static func _hush() -> void:
	for s in w.stones.duplicate(): _break(s)
	w.call = {}
	w.rest = HeartData.CALL.every
	w.stomp = 4.0


## A stone gets up: from the heaps the roof left, then from the walls.
static func _send(c: Dictionary) -> void:
	var from: Vector2
	if c.sent % 2 == 0 and not w.piles.is_empty() and w.piles[0].p.distance_to(middle()) > 240: from = w.piles.pop_front().p
	else: from = middle() + Vector2.from_angle(c.sent * 2.4 + 1.0 + Run.rand() * .5) * HeartData.CALL.far * HeartData.T
	c.sent += 1
	w.stones.append({"e": Spire._stand_in(Run.zone.get_parent(), from, HeartData.STONE_R, "mendstone"), "age": 0.0, "seed": c.sent * 7.3})
	_puff(from, 50, 4)


static func _break(s: Dictionary, loud := true) -> void:
	w.stones.erase(s)
	if loud:
		_puff(s.e.position, 55, 5)
		Sound.play("hit_earth", s.e.position)
	_gone(s.e)


# ---------------------------------------------------------------- light

static func pulse(d: float) -> float:
	var t: float = w.age - d / DeepData.VEIN_SPEED
	return 0.0 if t < 0 or w.dead else exp(-t / .5 * 2.2) * minf(1, t / .06)


static func lights() -> Array:
	var P := Run.P.position
	var out: Array = [[P, P, 470.0, -1.0]] + Hearth.lights()
	if alive(): out.append([w.e.position, w.e.position, 340.0 * (1 + .15 * pulse(0)), .6 + .35 * pulse(0)])
	for m in w.marks: out.append([m.p, m.p, 200.0, -.55])
	for s in w.stones: out.append([s.e.position, s.e.position, 130.0, .6])
	for h in w.hooks:
		if h.e != null: out.append([h.e.position, h.e.position, 170.0, .55])
	for l in HeartData.LAMPS: out.append([at(l), at(l), DeepData.LAMP[0], DeepData.LAMP[1]])
	return out


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or w.hooks.is_empty(): return
	var S := HeartData.T
	for v in HeartData.VEINS:
		var run := 0.0
		for i in v.size() - 1:
			var a := at(v[i])
			var b := at(v[i + 1])
			var n := 5
			for k in n:
				var p := a.lerp(b, float(k) / n)
				var q := a.lerp(b, float(k + 1) / n)
				var side := (b - a).normalized().orthogonal() * 9
				p += side * sin((i * n + k) * 1.9) * (0.0 if k == 0 else 1.0)
				q += side * sin((i * n + k + 1) * 1.9) * (0.0 if k == n - 1 else 1.0)
				var u := pulse(run)
				draw_line(p, q, Color("#2a120c"), 9)
				draw_line(p, q, Color("#4a2a20") if w.dead else Color("#7a2a1a").lerp(Color("#ff8a3a"), u), 4 + 2 * u)
				run += a.distance_to(b) / n / S
	# the slab's shadow, over the middle; it leans as its hooks go
	var b := slab()
	var c := b.get_center()
	if not w.fell:
		var sway: Vector2 = Vector2(sin(Run.time * 1.3), cos(Run.time * 1.1)) * (6 + 26 * w.lean)
		var u: float = clampf(w.drop / HeartData.DROP.secs, 0, 1)
		for q in 4: draw_colored_polygon(_square(c + sway * (1 - u), b.size.x / 2 + 14 - 10 * q, .1 * w.lean * (1 - u)), Color(0, 0, 0, .1 + .11 * u))
	else:
		# in pieces
		for q in 9:
			var p := b.position + Vector2((q % 3 + .5) / 3.0, (int(q / 3.0) + .5) / 3.0) * b.size + Vector2(Effects.hh(q * 3.1) - .5, Effects.hh(q * 5.7) - .5) * 40
			var pts := PackedVector2Array()
			for k in 6: pts.append(p + Vector2.from_angle((k + .75 * Effects.hh(q * 11 + k * 5.1)) * TAU / 6 + q) * (44 + 52 * Effects.hh(q * 7 + k * 2.3)))
			var sh := pts.duplicate()
			for k in 6: sh[k] += Vector2(5, 8)
			draw_colored_polygon(sh, Color(0, 0, 0, .3))
			draw_colored_polygon(pts, Deep.STONE.darkened(.32 + .1 * Effects.hh(q)))
			pts.append(pts[0])
			draw_polyline(pts, Deep.STONE.darkened(.1), 3, true)
	for l in w.piles: _pile(l.p, l.seed)
	for m in w.marks: _draw_mark(m)
	for i in 4:
		var h: Dictionary = w.hooks[i]
		var p := at(HeartData.HOOKS[i]) + Vector2(sin(Run.time * 60) * 4 * h.shake, 0)
		draw_circle(p + Vector2(4, 7), 30, Color(0, 0, 0, .4))
		draw_circle(p, 29, Deep.STONE.darkened(.35))
		draw_circle(p, 21, Deep.IRON_D)
		if h.e != null:
			draw_arc(p, 12, 0, TAU, 28, Deep.IRON.lightened(.25), 7, true)
			if h.c > 0: draw_arc(p, 27, -PI / 2, -PI / 2 + TAU * minf(1, h.c / HeartData.HOOK_NEED), 32, Color("#ffd9a8", .8), 4, true)
		else: draw_line(p - Vector2(12, 5), p + Vector2(9, 8), Deep.IRON, 6, true)
	for s in w.stones:
		var p: Vector2 = s.e.position
		var up: float = minf(1, s.age / .6)
		draw_circle(p + Vector2(6, 12) * up, 27, Color(0, 0, 0, .35))
		if s.age > .6: draw_line(p, p.move_toward(w.e.position, 70), Color("#ff8a3a", .28), 5, true)
		Deep.stone(self, p - Vector2(0, 8 * up), 30, Color("#8a7a6c"))
		draw_arc(p - Vector2(0, 8 * up), 32, 0, TAU, 28, Color("#ff9a4a", .5 + .4 * pulse(0)), 3, true)
	for d in w.dust:
		var k: float = d.t / d.total
		draw_circle(d.p + d.v * (1 - k), d.r * (1.4 - .4 * k), Color("#b8a88e", .3 * k))


static func _square(c: Vector2, r: float, turn: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in 4: out.append(c + Vector2.from_angle(PI / 4 + q * PI / 2 + turn) * r * sqrt(2))
	return out


func _pile(p: Vector2, s: float) -> void:
	for q in 13:
		var a := q * 2.4 + s
		Deep.stone(self, p + Vector2.from_angle(a) * 86 * sqrt(Effects.hh(q * 3.3 + s)), 9 + 15 * Effects.hh(q * 1.7 + s), Color("#75695c").darkened(.15 * Effects.hh(q + s)))


## Where the roof is about to fall: a shadow that closes, its cracks, and grit coming down.
func _draw_mark(m: Dictionary) -> void:
	var R: float = HeartData.ROOF.r
	var u: float = 1 - m.t / m.total
	draw_circle(m.p, R, Color(0, 0, 0, .16 + .3 * u))
	draw_circle(m.p, R * u, Color(0, 0, 0, .2))
	draw_arc(m.p, R, 0, TAU, 56, Color("#e0b070", .45 + .45 * u), 4, true)
	for q in 7:
		var a: float = q * TAU / 7 + m.seed
		var p: Vector2 = m.p
		for k in 4:
			var to: Vector2 = m.p + Vector2.from_angle(a + (Effects.hh(q * 5 + k + m.seed) - .5) * .7) * R * .94 * (k + 1) / 4.0 * minf(1, .35 + u)
			draw_line(p, to, Color("#0f0a08", .8), 5 - k, true)
			p = to
	for q in 9:
		var t := fmod(Run.time * 1.7 + Effects.hh(q * 9.1 + m.seed), 1.0)
		var p: Vector2 = m.p + Vector2.from_angle(q * 2.4 + m.seed) * R * .85 * Effects.hh(q * 4.4 + m.seed)
		draw_circle(p + Vector2(0, -60 * (1 - t)), 2 + 2 * u, Color("#d8c8ac", .7 * t))


## The Stoneheart from above (Enemy._draw): a golem of the mine's own rock, plated, its heart in its chest.
static func draw_it(e: Enemy) -> void:
	var r := e.r * 1.25
	var a := (Run.P.position - e.position).angle() if Run.P != null else 0.0
	var wide: bool = w.wide > 0
	var down: bool = e.stun > 0 or e.frozen > 0
	var c := Color("#bfe9ff") if e.frozen > 0 else (Color("#7a6a88") if e.stun > 0 else Color("#7d6b58"))
	var calls: bool = w.call.get("there", false)
	e.draw_circle(Vector2(8, 13), r * 1.25, Color(0, 0, 0, .42))
	var lift: float = 1 - clampf(w.raise / HeartData.STOMP.warn, 0, 1) if w.raise > 0 else 0.0
	DeepSouth.golem(e, Vector2.ZERO, r * (1 + .07 * sin(lift * PI)), a, c.darkened(.12 if wide else 0.0), .22 if wide else 0.0, false, 0.0 if down or calls else (lift * .9 if lift > 0 else sin(Run.time * 4) * .7))
	e.draw_set_transform(Vector2.ZERO, a)
	# its plates: whole, or gone but for stumps
	if not wide:
		for q in 6:
			var g := q * TAU / 6 + .52
			var pts := PackedVector2Array()
			for k in 4: pts.append(Vector2.from_angle(g + [-.42, .42, .34, -.34][k]) * r * [1.04, 1.04, .62, .62][k])
			e.draw_colored_polygon(pts, c.darkened(.5))
			for k in 4: pts[k] = pts[k].lerp((pts[0] + pts[1] + pts[2] + pts[3]) / 4, .16)
			e.draw_colored_polygon(pts, c.lightened(.16 if q % 2 else .06))
	var u := pulse(0)
	var big := r * (.42 if wide else .24) * (1 + .16 * u)
	e.draw_circle(Vector2(-r * .08, 0), big * 1.35, Color("#1a0a06"))
	e.draw_circle(Vector2(-r * .08, 0), big, Color("#c23a1a").lerp(Color("#ffb060"), u))
	e.draw_circle(Vector2(-r * .08, 0), big * .55, Color("#ffd9a0", .35 + .6 * u))
	for s in [-1.0, 1.0]: e.draw_circle(Vector2(r * .44, s * r * .13), r * .06, Color("#ffb060", .3 if down else 1.0))
	e.draw_set_transform(Vector2.ZERO)
	if wide: e.draw_arc(Vector2.ZERO, r * 1.5, -PI / 2, -PI / 2 + TAU * minf(1, w.wide / 9.0), 56, Color("#ffb060", .85), 4, true)


## Above people: the chains up to the slab, and the slab itself as it comes down.
class Over extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		var W := DeepHeart.w
		if get_parent() != Run.zone or W.hooks.is_empty() or W.fell: return
		var b := DeepHeart.slab()
		var c := b.get_center()
		var u: float = clampf(W.drop / HeartData.DROP.secs, 0, 1)
		var sway: Vector2 = Vector2(sin(Run.time * 1.3), cos(Run.time * 1.1)) * (6 + 26 * W.lean) * (1 - u)
		var pts := DeepHeart._square(c + sway, b.size.x / 2 * (1.3 - .3 * u), .1 * W.lean * (1 - u))
		# (order of the hooks: from the top left, clockwise; _square starts at the bottom right)
		for i in 4:
			var q: Vector2 = pts[(i + 2) % 4]
			if W.hooks[i].e != null: Deep.chain(self, DeepHeart.at(HeartData.HOOKS[i]), q, 0.0, .9)
			elif W.drop < 0: Deep.chain(self, q, q + (q - c).normalized() * 40 + Vector2(sin(Run.time * 2 + i) * 14, 40), .5, .8)
		# its edge up there, faint, so that it hides nothing; solid only as it falls
		var k: float = smoothstep(.45, 1.0, u)
		draw_colored_polygon(pts, Color(Deep.STONE.darkened(.25), .06 + .9 * k))
		var rim := pts.duplicate()
		rim.append(pts[0])
		draw_polyline(rim, Color(Deep.STONE.lightened(.2), .3 + .7 * k), 6, true)

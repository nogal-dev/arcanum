class_name Burrow
extends Node2D
## The gallery behind the quarry's north mouth (v0.117; places and numbers in BurrowData, its ground tools/carto/burrow.py):
## five rotten props hold it up. Knock them down from the deepest to the first and the whole of it comes down behind you, one
## stretch after another; begin by the wrong end and it leaves a hollow. Fire runs from one to the next, and then you only run.
## How it ended waits in Save.d.quarry.north ("whole", "half") until you are outside, where Quarry shuts the mouth.

static var w := {}
var _over: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * BurrowData.T
static func on(zone: Zone) -> bool: return zone != null and zone.id == BurrowData.ZONE and not w.is_empty()


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != BurrowData.ZONE: return
	w = {"world": world, "zone": zone, "at": [0.0], "way": BurrowData.WAY.map(func(q): return sq(q)), "props": [], "end": "", "follow": -1.0, "fire": -1.0, "out": -1.0, "next": -1.0, "talked": false}
	for i in range(1, w.way.size()): w.at.append(w.at[-1] + w.way[i - 1].distance_to(w.way[i]))
	var n := BurrowData.PROPS.size()
	var s: Array = BurrowData.PROPS.map(func(q): return along(sq(q)))
	for i in n:
		# each prop's stretch goes half way to its neighbours; the deepest holds up the nest, the first the way in
		var from: float = -400.0 if i == 0 else (s[i - 1] + s[i]) / 2
		var to: float = (s[i] + s[i + 1]) / 2 if i < n - 1 else s[i] + 120
		w.props.append({"i": i, "c": sq(BurrowData.PROPS[i]), "from": from, "to": to, "hurt": 0.0, "gone": false, "burn": -1.0, "fall": -1.0, "down": false, "stones": [],
			"e": Spire._stand_in(world, sq(BurrowData.PROPS[i]), BurrowData.PROP_R, "burrow-%d" % i), "body": Deep._disc(zone, sq(BurrowData.PROPS[i]), 17, Zone.L_WALK)})
	for q in BurrowData.NEST:
		var lv := Rules.zone_levels(zone.id)
		var e: Enemy = world.add_creature(Enemy.make(q[2], sq(q), lv[1] if q[2] == "spiker" else lv[0]))
		e.set_meta("nest", true)
	var v := Burrow.new()
	v.name = "Burrow"
	v.z_index = 1
	zone.add_child(v)


## How far from the end of the gallery a place is, along its middle.
static func along(p: Vector2) -> float:
	var best := 0.0
	var bd := INF
	for i in range(1, w.way.size()):
		var q := Geometry2D.get_closest_point_to_segment(p, w.way[i - 1], w.way[i])
		if q.distance_to(p) < bd:
			bd = q.distance_to(p)
			best = w.at[i - 1] + w.way[i - 1].distance_to(q)
	return best
static func point(s: float) -> Vector2:
	for i in range(1, w.way.size()): if s <= w.at[i]: return w.way[i - 1].lerp(w.way[i], clampf((s - w.at[i - 1]) / (w.at[i] - w.at[i - 1]), 0, 1))
	return w.way[-1]


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("burrow-")
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on(Run.zone): return
	var p: Dictionary = w.props[int(e.trouble.substr(7))]
	if p.gone: return
	if el == "fire":
		_burn(p.i)
		return
	p.hurt += BurrowData.TICK if form in ["channel", "beam", "orbit", "aura"] else 1.0
	Sound.play("creak", p.c, 0, .8 - .12 * p.hurt)
	Run.ring(p.c.x, p.c.y, 26, Color("#c8a878"), .25)
	if not w.talked:
		w.talked = true
		Run.txt(p.c.x, p.c.y - 40, T(BurrowData.WORDS.prop), "#e8dcc0", false, 2.4)
	if p.hurt >= BurrowData.BEARS: _break(p)


## Fire: this one, and the rest one after another. They give out from the deepest, because the draught feeds that end.
static func _burn(i: int) -> void:
	if w.fire >= 0: return
	w.fire = 0.0
	# (nothing will stop it now, whether you stay to see it or not)
	if w.end == "":
		w.end = "whole"
		_note()
	Sound.play("hit_fire", w.props[i].c, 3, .7)
	for p in w.props: if not p.gone: p.burn = -.001 - absf(p.i - i) * BurrowData.CATCHES


static func _break(p: Dictionary) -> void:
	if p.gone: return
	p.gone = true
	p.fall = 0.0
	p.body.queue_free()
	p.e.no_death = true
	p.e.hp = 0
	Sound.play("hit_plant", p.c, 4, .6)
	Sound.play("groan", p.c, 0, .8)
	Run.shake = maxf(Run.shake, .2)
	# with a deeper one still standing, the roof leaves a hollow behind; and from there to the way out it all follows
	if w.end == "":
		if w.props.any(func(o): return o.i < p.i and not o.gone):
			w.end = "half"
			w.next = BurrowData.FOLLOWS
			Run.toast(T(BurrowData.WORDS.wrong), Color("#e0b98a"))
		elif w.props.all(func(o): return o.gone): w.end = "whole"
		if w.end != "": _note()


static func _note() -> void:
	Quarry._d()["north"] = w.end
	Save.save()


static func update(dt: float) -> void:
	if not on(Run.zone): return
	var P := Run.P
	var s := along(P.position)
	if w.fire >= 0:
		w.fire += dt
		for p in w.props: if not p.gone and p.burn < 0 and p.burn > -90: p.burn = minf(0, p.burn + dt) if p.burn + dt < 0 else .001
		for p in w.props:
			if p.gone or p.burn <= 0: continue
			p.burn += dt
			if P.position.distance_to(p.c) < 40 and fmod(p.burn, .5) < dt: Combat.hit_player(P.max * .03, "fire", null, {"x": p.c.x, "y": p.c.y})
		# (from the deepest on, one after another)
		var up: Array = w.props.filter(func(p): return not p.gone)
		if not up.is_empty() and w.fire > BurrowData.BURNS + (w.props.size() - up.size()) * BurrowData.FOLLOWS: _break(up[0])
	if w.next >= 0:
		w.next -= dt
		if w.next < 0:
			var up: Array = w.props.filter(func(p): return not p.gone and w.props.any(func(o): return o.gone and o.i < p.i))
			if not up.is_empty():
				_break(up[0])
				w.next = BurrowData.FOLLOWS
	for p in w.props:
		if p.fall < 0 or p.down: continue
		p.fall += dt
		Run.shake = maxf(Run.shake, .05 + .05 * p.fall)
		if fmod(p.fall, .4) < dt:
			var q := point(randf_range(maxf(0, p.from), p.to)) + Vector2(randf_range(-80, 80), randf_range(-60, 60))
			Run.ring(q.x, q.y, 14, Color("#b8a88c"), .3)
			Sound.play("hit_earth", q, -10, randf_range(1, 1.5))
		if p.fall >= BurrowData.HOLDS: _down(p, s)
	if w.out >= 0:
		w.out += dt
		Run.fade = 1.0
		if w.out > .5: _crawl()


## A stretch of roof comes down: stones across it from wall to wall, and nobody left under it.
static func _down(p: Dictionary, s: float) -> void:
	p.down = true
	Run.shake = maxf(Run.shake, .6)
	Sound.play("hit_earth", p.c, 6, .45)
	Sound.play("grille", p.c, -2, .4)
	var a := maxf(0, p.from)
	var n := int((p.to - a) / 46) + 1
	for i in n:
		var c := point(lerpf(a, p.to, (i + .5) / n))
		var u := (point(lerpf(a, p.to, (i + .5) / n) + 10) - c).normalized().orthogonal()
		for k in [-2, -1, 0, 1, 2]:
			var q: Vector2 = c + u * k * 50 + Vector2(Effects.hh(p.i * 31 + i * 7 + k) - .5, Effects.hh(p.i * 17 + i * 5 + k) - .5) * 26
			p.stones.append([q, Effects.hh(i * 3.1 + k + p.i) * TAU, .74 + .4 * Effects.hh(i + k * 2.3), 1 + (i * 5 + k + 2 + p.i) % 3, randf_range(0, .28)])
			Deep._disc(w.zone, q, 30, Zone.L_WALK | Zone.L_MAGIC)
	for e in Run.E: if e.trouble == "" and e.hp > 0 and _under(p, along(e.position)): Combat.deal(e, e.max * 2, Color("#e8dcc0"), true)
	if w.out >= 0: return
	# you under it, or shut in behind it
	if s < p.to - 6:
		var under: bool = s > p.from
		if under: Combat.hit_player(minf(Run.P.max * BurrowData.HURT, Run.P.hp - 1), "", null, {"x": p.c.x, "y": p.c.y})
		w.end = "half"
		w.out = 0.0
		_note()
static func _under(p: Dictionary, s: float) -> bool: return s >= p.from and s <= p.to


static func _crawl() -> void:
	var out := Quarry.outside()
	w.world.enter_zone(QuarryData.ZONE, out)
	Run.toast(T(BurrowData.WORDS.caught), Color("#e0b98a"))


## [[a, b, reach, strength]] for the dark (Forge.Dark).
static func lights() -> Array:
	var P: Vector2 = Run.P.position
	var out: Array = [[P, P, 360.0, -1.0], [w.way[-1], w.way[-1], 330.0, -.8]]
	if not w.props[0].down: out.append([w.way[0], w.way[0], 300.0, .6 + .08 * sin(Run.time * 2)])
	for p in w.props: if p.burn > 0 and not p.down: out.append([p.c, p.c, 300.0 + 30 * sin(Run.time * 9 + p.i), minf(1, p.burn * 2) * (.9 if not p.gone else .4)])
	return out + Hearth.lights()


# ---------------------------------------------------------------- how it looks

func _ready() -> void:
	_over = Node2D.new()
	_over.z_as_relative = false
	_over.z_index = 5
	_over.draw.connect(_draw_over)
	add_child(_over)


func _process(_dt: float) -> void:
	queue_redraw()
	_over.queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or w.is_empty(): return
	# the warm bed where they lay, at the end
	if not w.props[0].down:
		for i in 14:
			var c: Vector2 = w.way[0] + Vector2.from_angle(i * 2.4) * (12 + 7.0 * i)
			var g := .5 + .5 * sin(Run.time * 1.6 + i * 1.7)
			draw_circle(c, 7 + 3 * Effects.hh(i), Color("#1b1210"))
			draw_circle(c, 5 + 3 * Effects.hh(i), Color("#7a2a12").lerp(Color("#e8742a"), g * .6))
	for p in w.props:
		var size := 1.0
		if not p.gone: MineArt.pic(self, "prop-burning" if p.burn > 0 else "prop-whole", p.c + Vector2(randf_range(-1, 1), 0) * (p.hurt if p.hurt > 0 else 0.0), 0, size, Color.WHITE, Vector2(5, 7))
		elif not p.down: MineArt.pic(self, "prop-broken", p.c)


func _draw_over() -> void:
	if get_parent() != Run.zone or w.is_empty(): return
	for p in w.props:
		if p.burn > 0 and not p.down:
			for i in 7:
				var k := fmod(Run.time * 1.4 + i * .37 + p.i, 1.0)
				_over.draw_circle(p.c + Vector2(sin(i * 2.1 + Run.time * 3) * 11, 8 - k * 40), (1 - k) * 11, Color(1, .35 + .45 * (1 - k), .1, (1 - k) * .75))
		if p.fall >= 0 and not p.down:
			# what is about to come down: its shadow grows, and grit falls
			var k := clampf(p.fall / BurrowData.HOLDS, 0, 1)
			var a := maxf(0, p.from)
			for i in 9:
				var c := Burrow.point(lerpf(a, p.to, (i + .5) / 9)) + Vector2.from_angle(i * 2.4) * 34
				_over.draw_circle(c, 20 + 34 * k, Color(0, 0, 0, .07 + .13 * k))
				if fmod(Run.time * 2.3 + i * .31, 1.0) < .5: _over.draw_circle(c + Vector2(i * 7 % 23 - 11, fmod(Run.time * 90 + i * 13, 44) - 22), 2.2, Color("#c8b89a", .8))
		if p.down:
			for q in p.stones:
				var t := clampf((p.fall - BurrowData.HOLDS - q[4]) / .22, 0, 1)
				if t <= 0: continue
				MineArt.pic(_over, "heap-%d" % q[3], q[0], q[1], q[2] * (1.5 - .5 * t), Color(1, 1, 1, t), Vector2(5, 7))
			p.fall = minf(p.fall + get_process_delta_time(), 60)

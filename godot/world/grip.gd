class_name Grip
extends Node2D
## Taking hold of things (v0.88; numbers and words in GripData), for any zone.
##
## things: what is pushed and pulled, one dictionary each, added by its zone when it is laid out:
##   r       its half width, for where you stand
##   at      () -> Vector2, where it is
##   sides   () -> [Vector2], the ways you can face it to take hold (from you into it): two for a cart, four for a block
##   shift   (way: Vector2, by: float) -> bool, moves it by that many units along way (by below 0: toward you); false if it can't
##   turn    (way: Vector2) -> Vector2, optional: which way you face once it has moved, for what follows a bend; you
##           turn with it, and go on with the same key held
##   aside   optional: true for what stands free (a column, a block): it also goes to your left and right, still held
##   speed   () -> float, units a second
##   free    () -> bool, optional: can it be moved now?
##   half    (way) -> float, optional: how far its edge is that way, for what isn't square; you then take hold anywhere
##           along that side (long: (way) -> float, how far along)
##   from    (p) -> bool, optional: can it be held from there?
##   say     optional, the words of the prompt
##   spin    (by: float) -> bool, for a beam you walk round (v0.111): turns it by that many radians, false if it won't go.
##           With bar () -> float, the angle it lies at; ring, how far from the middle you walk; off, how far behind it, in
##           radians. It goes clockwise; you go on round with the same key held, or turning the stick
##   push, pull   optional, both true: a puzzle's piece can go one way only. Pulling one never starts its puzzle again:
##           that belongs to the puzzle itself (a button in the floor as you come in, the owner's rule)
## rocks: what is carried: {p, r, weighs, body, age, put}; put (Vector2) is called when it is set down. Something of its
## own (Ilvo's glass, v0.102) may add: draw (ci, p, size); place, called by the button instead of choosing a spot; prompt,
## what the button would do now; dropped, called when a dash or a blow makes you drop it; delicate, so you may run with it.

static var things: Array = []
static var rocks: Array = []
## What you have in hand: {} or {what: "push", thing, way, go, side, input} or {what: "carry", rock, from, putting, spot, no, stick}.
static var held := {}
## What the button would take hold of now: {what, thing or rock, way}.
static var target := {}
static var _full_t := -9.0
var _over: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func busy() -> bool: return not held.is_empty()
static func pushing() -> bool: return busy() and held.what == "push"
static func carrying() -> bool: return busy() and held.what == "carry"
## Dragging somebody tied up behind you, by the rope (v0.118): you walk as you like, and they come after.
static func dragging() -> bool: return busy() and held.what == "drag"
static func delicate() -> bool: return carrying() and held.rock.get("delicate", false)
static func putting() -> bool: return carrying() and held.putting


static func lay(zone: Zone) -> void:
	things = []
	rocks = []
	held = {}
	target = {}
	var g := Grip.new()
	g.name = "Grip"
	g.z_index = -1
	zone.add_child(g)
	g._over = Node2D.new()
	g._over.z_index = 6
	g._over.draw.connect(g._draw_over)
	g.add_child(g._over)
	var words := Words.new()
	words.z_index = 8
	words.visibility_layer = GameWorld.LABELS
	g.add_child(words)


static func add_rock(p: Vector2, r: float, weighs: int, put := Callable()) -> Dictionary:
	var st := Storeys.here(p)
	var k := {"p": p, "r": r, "weighs": weighs, "age": 0.0, "body": Deep._disc(Run.zone, p, r, Storeys.walk(st)), "put": put, "storey": st}
	rocks.append(k)
	return k


static func drop_rock(k: Dictionary) -> void:
	if carrying() and is_same(held.rock, k): held = {}
	k.body.queue_free()
	rocks = rocks.filter(func(o: Dictionary) -> bool: return not is_same(o, k))


static func in_hand(k: Dictionary) -> bool: return carrying() and is_same(held.rock, k)


## What the rocks lying in this box weigh (the one in your arms weighs with you).
static func weight_in(b: Rect2) -> int:
	var n := 0
	for k in rocks: if not in_hand(k) and b.has_point(k.p): n += int(k.weighs)
	return n


static func weight_held() -> int: return int(held.rock.weighs) if carrying() else 0


# ---------------------------------------------------------------- taking hold

static func _stand(thing: Dictionary, way: Vector2, along := 0.0) -> Vector2:
	return (thing.at.call() as Vector2) - way * ((float(thing.half.call(way)) if thing.has("half") else float(thing.r)) + Run.P.r + GripData.GAP) + way.orthogonal() * along


## Where along that side you are.
static func _along(thing: Dictionary, way: Vector2, p: Vector2) -> float:
	if not thing.has("long"): return 0.0
	var most: float = thing.long.call(way)
	return clampf((p - (thing.at.call() as Vector2)).dot(way.orthogonal()), -most, most)


## Behind the beam you walk round, and which way that is.
static func _behind(thing: Dictionary) -> Vector2: return (thing.at.call() as Vector2) + Vector2.from_angle(float(thing.bar.call()) - float(thing.off)) * float(thing.ring)
static func _round(thing: Dictionary) -> Vector2: return Vector2.from_angle(float(thing.bar.call()) - float(thing.off) + PI / 2)


static func _free(thing: Dictionary) -> bool: return not thing.has("free") or thing.free.call()


## Looks for what you could take hold of from where you are.
static func near(P: Player) -> bool:
	target = {}
	var best := 1e9
	for k in rocks:
		if int(k.get("storey", 0)) != P.storey: continue
		var d: float = P.position.distance_to(k.p) - k.r - P.r
		if d < GripData.LIFT_REACH and d < best and Heights.step(Run.zone, P.position, k.p) == 0:
			best = d
			target = {"what": "carry", "rock": k}
	for e in Run.E:
		if e.yielded != "tied" or not Storeys.together(e, P): continue
		var d: float = P.position.distance_to(e.position) - e.r - P.r
		if d < GripData.LIFT_REACH and d < best and Heights.step(Run.zone, P.position, e.position) == 0:
			best = d
			target = {"what": "drag", "who": e}
	if P.storey > 0: return not target.is_empty()      # (upstairs there is only what you brought)
	for th in things:
		if not _free(th): continue
		if th.has("spin"):
			var b := P.position.distance_to(_behind(th))
			if b < GripData.SPIN_REACH and b < best:
				best = b
				target = {"what": "push", "thing": th, "way": _round(th), "along": 0.0}
			continue
		for way in th.sides.call():
			var along := _along(th, way, P.position)
			var s := _stand(th, way, along)
			var d := P.position.distance_to(s)
			if d < GripData.REACH and d < best and not Run.zone.bad_step(s, P.r - 2) and (not th.has("from") or th.from.call(s)):
				best = d
				target = {"what": "push", "thing": th, "way": way, "along": along}
	return not target.is_empty()


## Is the beam you could take nearer than that?
static func nearer(p: Vector2, than: Vector2) -> bool: return target.what == "push" and target.thing.has("spin") and p.distance_to(_behind(target.thing)) < p.distance_to(than)


## The interact button.
static func press() -> void:
	if not busy():
		if target.is_empty(): return
		held = target.merged({"go": 0.0, "side": 0.0, "input": Vector2.ZERO, "putting": false, "spot": Vector2.ZERO, "no": "", "stick": Vector2.ZERO, "from": Vector2.ZERO})
		if held.what == "carry":
			held.from = held.rock.p
			held.rock.body.collision_layer = 0
		Sound.play("latch", Run.P.position)
	elif pushing() or dragging(): let_go()
	elif held.rock.has("place"): held.rock.place.call()
	elif not held.putting:
		held.putting = true
		_aim()
	elif held.no != "": Run.txt(held.spot.x, held.spot.y - 44, T(held.no), "#ff9a8a")
	else: _set_down(held.spot)


## Not there after all: it stays in your arms.
static func cancel() -> void:
	if carrying(): held.putting = false


## Let go of whatever it is: a rock falls at the nearest clear spot, or goes back to where it was.
static func let_go() -> void:
	if not busy(): return
	if held.what in ["push", "drag"]:
		held = {}
		return
	if held.rock.has("place"): return
	var P := Run.P
	var a := (P.aim - P.position).angle()
	for i in 12:
		var p: Vector2 = P.position + Vector2.from_angle(a + ceili(i / 2.0) * (1 if i % 2 else -1) * TAU / 12) * (held.rock.r + P.r + 6)
		if _no(p) == "": return _set_down(p)
	_set_down(held.from)


static func _set_down(p: Vector2) -> void:
	var k: Dictionary = held.rock
	k.p = p
	k.storey = Storeys.here(p)
	k.body.position = p
	k.body.collision_layer = Storeys.walk(k.storey)
	held = {}
	Conjure.eat()
	Sound.play("hit_earth", p)
	if k.put.is_valid(): k.put.call(p)
	Deep.rock_set(p)


static func _no(p: Vector2) -> String:
	if Heights.level(Run.zone, p) > Heights.level(Run.zone, Run.P.position): return HearthData.HIDDEN
	return Hearth.clear_at(p, held.rock.r)


static func _aim() -> void:
	held.spot = Conjure.pointed(held.rock.r + Run.P.r + 4, GripData.PUT_REACH, held)
	held.no = _no(held.spot)


## With something in your arms, no magic.
static func full() -> void:
	if Run.time - _full_t < 1.5: return
	_full_t = Run.time
	Run.txt(Run.P.x, Run.P.y - 60, T(GripData.FULL), "#b9b3dc")


# ---------------------------------------------------------------- each frame

## Before you move: with your hands on something, walking moves it, and you with it.
static func drive(P: Player, dt: float, dash: bool, cast: bool) -> void:
	for k in rocks: k.age += dt
	if not busy(): return
	if P.stun > 0 or P.frozen > 0 or Vector2(P.kx, P.ky).length() > GripData.KNOCK or P.hp <= 0 or dash:
		if carrying() and held.rock.has("dropped"):
			var k: Dictionary = held.rock
			drop_rock(k)
			k.dropped.call()
		let_go()
		return
	if carrying():
		if cast and not held.putting: full()
		if held.putting: _aim()
		return
	if dragging():
		if cast or not is_instance_valid(held.who) or held.who.yielded != "tied" or held.who.position.distance_to(P.position) > SightData.ROPE * 3: let_go()
		return
	var th: Dictionary = held.thing
	# (you let go to fight)
	if cast or not _free(th):
		let_go()
		return
	var way: Vector2 = held.way
	var m := P.move
	P.move = Vector2.ZERO
	P.slide = Vector2.ZERO
	if th.has("spin"): return _walk_round(P, th, m, dt)
	var s := _stand(th, way, held.along)
	if P.position.distance_to(s) > 2:
		P.position = P.position.move_toward(s, GripData.STEP_IN * dt)
		return
	# what you hold keeps its meaning round a bend; press another way, and it is read again
	if m.length() < .3:
		held.go = 0.0
		held.side = 0.0
	elif (held.go == 0 and held.side == 0) or m.normalized().dot(held.input) < .7:
		var k := m.normalized().dot(way)
		var aside: float = m.normalized().dot(way.orthogonal()) if th.get("aside", false) else 0.0
		held.go = signf(k) if absf(k) > .4 and absf(k) >= absf(aside) else 0.0
		held.side = signf(aside) if held.go == 0 and absf(aside) > .4 else 0.0
		held.input = m.normalized()
	if held.side != 0:
		var to: Vector2 = way.orthogonal() * held.side
		var go: float = th.speed.call() * dt * GripData.PULLS
		if Run.zone.bad_step(P.position + to * go, P.r - 1) or Heights.step(Run.zone, P.position, P.position + to * (go + P.r)) != 0: return
		if th.shift.call(to, go): P.position = _stand(th, way, held.along)
		return
	var d: float = held.go
	if d == 0 or not th.get("push" if d > 0 else "pull", true): return
	var by: float = th.speed.call() * dt * (1.0 if d > 0 else -GripData.PULLS)
	# pulling, there has to be room behind you
	if d < 0 and (Run.zone.bad_step(P.position + way * by, P.r - 1) or Heights.step(Run.zone, P.position, P.position + way * by - way * P.r) != 0): return
	if not th.shift.call(way, by): return
	if th.has("turn"): held.way = th.turn.call(way)
	P.position = _stand(th, held.way, held.along)


## Round a beam: you stay behind it wherever it goes, even when it takes you back.
static func _walk_round(P: Player, th: Dictionary, m: Vector2, dt: float) -> void:
	held.way = _round(th)
	if not held.get("there", false):
		P.position = P.position.move_toward(_behind(th), GripData.STEP_IN * dt)
		held.there = P.position.distance_to(_behind(th)) < 2
		return
	if m.length() < .3: held.go = 0.0
	elif held.go == 0 or m.normalized().dot(held.input) < .7:
		held.go = 1.0 if m.normalized().dot(held.way) > .3 else 0.0
		held.input = m.normalized()
	if held.go > 0: th.spin.call(float(th.speed.call()) * dt / float(th.ring))
	# (it may have been let go as it shut)
	if pushing():
		P.position = _behind(th)
		held.way = _round(th)


## A square block's four sides, for the things of zones to come.
static func four_sides() -> Array: return [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]


static func slow() -> float: return GripData.CARRY if carrying() else SightData.DRAG if dragging() else 1.0


## How whoever is tied moves: after you, while you have their rope.
static func tow(e: Enemy) -> Vector2:
	if not dragging() or held.who != e: return Vector2.ZERO
	var d := Run.P.position - e.position
	var over := d.length() - SightData.ROPE
	if over <= 0: return Vector2.ZERO
	e.rotation_face = lerp_angle(e.rotation_face, d.angle(), .1)
	return d.normalized() * minf(over * 12, 260)


## Which way you face with your hands on something (null: where you aim).
static func facing():
	if pushing(): return held.way.angle()
	if dragging() and is_instance_valid(held.who): return (held.who.position - Run.P.position).angle()
	return null


# ---------------------------------------------------------------- drawing

func _process(_dt: float) -> void:
	queue_redraw()
	_over.queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null: return
	for k in rocks:
		if in_hand(k) or (Storeys.on() and not Storeys.shows(int(k.get("storey", 0)), k.p)): continue
		var u: float = minf(1, k.age / .35)
		_rock(self, k, k.p, (u * (1.25 - .25 * u)) * Deep.size_at(k.p), true)


## The mine's loose rocks have their pictures; the one you raise is drawn.
static func _rock(ci: CanvasItem, k: Dictionary, p: Vector2, size: float, ground: bool) -> void:
	if k.has("draw"): k.draw.call(ci, p, size)
	elif k.has("i"): MineArt.rock(ci, k.i, p, k.r, size, ground)
	else: draw_rock(ci, p, k.r, size, ground)


static func _outline(k: Dictionary) -> PackedVector2Array:
	if not k.has("i"): return Hearth._rock_ring(k.r * 1.16)
	var pts := MineArt.outline("rock-%d" % (int(k.i) % 3 + 1)).duplicate()
	for q in pts.size(): pts[q] *= MineArt.rock_size(k.r)
	return pts


## It bursts up out of the ground, and settles.
static func draw_rock(ci: CanvasItem, p: Vector2, r: float, k: float, ground: bool) -> void:
	if k < .1: return      # (not there yet: nothing to fill)
	var R := r * 1.16 * k
	if ground:
		for q in 9: ci.draw_circle(p + Vector2.from_angle(q * TAU / 9 + r) * R * (1.02 + .16 * Effects.hh(q + r)), 5 * k * r / 29, Color("#5a4c3e"))
	for ring in [[1.0, "#4b4036", Vector2(5, 8)], [1.0, "#62564a", Vector2.ZERO], [.76, "#85786a", Vector2(-3, -4)], [.4, "#a09282", Vector2(-7, -9)]]:
		if not ground and ring[1] == "#4b4036": continue
		var pts := Hearth._rock_ring(R * ring[0])
		for q in pts.size(): pts[q] += p + ring[2] * k * r / 29
		ci.draw_colored_polygon(pts, Color(ring[1]))
	var z := k * r / 29
	ci.draw_polyline(PackedVector2Array([p + Vector2(-16, 8) * z, p + Vector2(-3, 2) * z, p + Vector2(4, 13) * z, p + Vector2(17, 9) * z]), Color("#4b4036"), 2.5, true)


## What you carry, over you; and where it would go.
func _draw_over() -> void:
	if get_parent() != Run.zone or Run.P == null or Run.quiet: return
	if not carrying(): return
	var P := Run.P
	var way := (P.aim - P.position).normalized()
	# (between your hands: Cartographer v997 draws them round a rock this far ahead)
	var at: Vector2 = P.position + way * (23 * Player.SIZE.get(Save.d.get("race", "human"), 1.0) + maxf(0, held.rock.r - 22) * .6)
	_rock(_over, held.rock, at, .84, false)
	if held.putting: Hearth.draw_spot(_over, [_outline(held.rock)], held.spot, Color("#e8d9c0"), held.no != "", GripData.PUT_REACH)


class Words extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent().get_parent() != Run.zone or Run.quiet or Run.P == null or Conjure.is_open() or Run.talk_to != "grip": return
		var key := {"key": Controls.prompt("interact")}
		if Grip.pushing() and Grip.held.thing.has("spin"): _say(GripData.LET_GO, key, Grip.held.thing.at.call() + Vector2(0, 108))
		elif Grip.dragging(): _say(GripData.LET_GO, key, Run.P.position + Vector2(0, 58))
		elif Grip.target.get("what", "") == "drag" and not Grip.busy(): _say(SightData.DRAG_THEM, key, Grip.target.who.position + Vector2(0, -Grip.target.who.r - 22))
		elif Grip.pushing(): _say(GripData.LET_GO, key, Run.P.position + Vector2(0, 58 if Grip.held.way.y < .5 else -46))
		elif Grip.putting(): _say(GripData.HERE, key, Run.P.position + Vector2(0, 58))
		elif Grip.carrying() and Grip.held.rock.has("prompt"):
			var s: String = Grip.held.rock.prompt.call()
			if s != "": _say(s, key, Run.P.position + Vector2(0, 58))
		elif Grip.carrying(): _say(GripData.PUT, key, Run.P.position + Vector2(0, 58))
		elif Grip.target.get("what", "") == "carry": _say(GripData.LIFT, key, Grip.target.rock.p + Vector2(0, -Grip.target.rock.r - 22))
		elif Grip.target.get("what", "") == "push" and Grip.target.thing.has("spin"): _say(Grip.target.thing.say, key, Grip.target.thing.at.call() + Vector2(0, 108))
		elif Grip.target.get("what", "") == "push" and Grip.target.thing.has("say"): _say(Grip.target.thing.say, key, Run.P.position + Vector2(0, -46))
		elif Grip.target.get("what", "") == "push": _say(GripData.TAKE, key, Grip.target.thing.at.call() + Vector2(0, -Grip.target.thing.r - 22))

	func _say(s: String, key: Dictionary, p: Vector2) -> void: Look.wtext(self, Look.BODY, 14, tr(s).format(key), p, Color("#ffd76a"))

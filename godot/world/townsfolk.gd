class_name Townsfolk
extends Node2D
## The people who come and go in a town (v0.95): each walks up and down one of the zone's "walks" (the capital's ring
## streets and stairs, from tools/carto/capital.py), stops now and then, and stands aside to look at you as you pass.
## They are nobody in particular: you don't talk to them. When the town fears you, the streets are empty.

const DIR := "res://assets/people/town/"
const LOOKS := ["villager", "villager_f", "elder", "mother", "courier", "monk", "noble", "sailor", "girl", "carpenter"]
const PER_WALK := 3
const SPEED := 52.0
const ASIDE := 44.0  # nearer than this, they stop and look at you

var _t := 0.0
var _all: Array = []  # {spr, pts, i, dir, wait, pos, speed}


static func lay(zone: Zone) -> void:
	var walks: Array = zone.map.get("walks", [])
	if walks.is_empty() or zone.has_node("Townsfolk"): return
	var n := Townsfolk.new()
	n.name = "Townsfolk"
	n.z_index = 2  # with the people
	var k := 0
	for w in walks:
		var pts: Array = w.map(func(q): return Vector2(q[0], q[1]))
		for j in PER_WALK:
			var s := Sprite2D.new()
			s.texture = load(DIR + LOOKS[k % LOOKS.size()] + ".png")
			s.centered = false
			s.offset = Vector2(-71, -72)
			s.scale = Vector2.ONE * Player.SPR
			n.add_child(s)
			var i := int((j + .5) / PER_WALK * (pts.size() - 1))
			n._all.append({"spr": s, "pts": pts, "i": i, "dir": 1 if k % 2 == 0 else -1, "wait": 0.0, "pos": pts[i], "side": 9.0 * (k % 3 - 1), "speed": SPEED * (.8 + .1 * (k % 5))})
			k += 1
	zone.add_child(n)


func _process(dt: float) -> void:
	if Run.mode != "play" or is_queued_for_deletion() or get_parent().is_queued_for_deletion(): return
	visible = not (Karma.stage(get_parent().def.id)[1] in ["guards", "alarm"])
	if not visible: return
	var P := Run.P
	# few are out the night the lamps die
	var night := Lamps.night()
	# (every night fewer, and each goes in or comes out while you aren't looking)
	var late := Daytime.dark_out()
	for k in _all.size():
		var out: bool = not night or k % 4 == 0
		if late and k % 5 != 0: out = false
		if out != _all[k].spr.visible and P != null and not night and not Daytime.rushing() and _t > 1 and P.position.distance_to(_all[k].pos) < 700: out = not out
		_all[k].spr.visible = out
	_t += dt
	# the quarter is silent: they stop where they are, and listen
	var four := Homes.still()
	var hush := Hush.silent() or four
	var crowd := Hush.gathered()
	for w in _all:
		var look: float = w.spr.rotation - PI / 2
		if P != null and P.position.distance_to(w.pos) < ASIDE: look = (P.position - w.pos).angle()
		elif hush:
			look = ((Homes.bell_at() if four and get_parent().id == "capgate" else Hush.mill(HushData.MILL)) - w.pos).angle()
			# whoever was going by where the quarter now waits for you, further along (as the place loads: none is seen to jump)
			if crowd and (Hush.crowded(w.pos) or _all.any(func(o): return o != w and o.pos.distance_to(w.pos) < 40)):
				w.i = (w.i + 1) % w.pts.size()
				w.pos = w.pts[w.i]
		elif w.wait > 0: w.wait -= dt
		else:
			if w.i + w.dir < 0 or w.i + w.dir >= w.pts.size():
				w.dir = -w.dir
				w.wait = randf_range(1, 4)
				continue
			if crowd and Hush.crowded(w.pts[w.i + w.dir]):   # (they don't push through the crowd: back the way they came)
				w.dir = -w.dir
				w.wait = randf_range(1, 3)
				continue
			var a: Vector2 = w.pts[w.i]
			var b: Vector2 = w.pts[w.i + w.dir]
			var to: Vector2 = b + (b - a).orthogonal().normalized() * (10 + w.side)  # each keeps to their side
			w.pos = w.pos.move_toward(to, w.speed * dt)
			look = (to - w.pos).angle() if w.pos != to else look
			if w.pos.distance_to(to) < 2:
				w.i += w.dir
				if randf() < .06: w.wait = randf_range(1.5, 5)
		w.spr.position = w.pos
		w.spr.rotation = lerp_angle(w.spr.rotation, look + PI / 2, minf(1, dt * (2 if hush else 8)))

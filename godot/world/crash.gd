class_name Crash
## Thrown against something (v0.175, docs/choques.md): it hurts by how hard it was thrown, as a share of its whole life, never by the spell. Against another
## creature, half, and both take it. Once every two seconds. It is no other hit of yours: it sets nothing off and teaches nothing.

const HARD := .07      # (wind's nova, trap and orb; earth's orb)
const FAIR := .05      # (water's nova and lance, wind's lance)
const REST := 2.0
const SLOW := 130.0      # (slower than this it is no blow)
const WATCH := .6


## Whoever has just been shoved: if it runs into something before it slows down, it takes that. `with`: those thrown along with it don't count.
static func fling(e: Body, share: float, with = null) -> void:
	if e is Enemy and e.trouble == "": e.set_meta("hurled", [Run.time, share, with])


## (Enemy.move) After it has moved.
static func check(e: Enemy, shove: Vector2) -> void:
	var h: Array = e.get_meta("hurled")
	if Run.time - h[0] > WATCH or shove.length() < SLOW or e.hp <= 0:
		e.remove_meta("hurled")
		return
	var way := shove.normalized()
	for i in e.get_slide_collision_count():
		if way.dot(e.get_slide_collision(i).get_normal()) < -.35:
			_blow(e, h[1])
			e.kx *= .1
			e.ky *= .1
			e.remove_meta("hurled")
			return
	for o: Enemy in Run.E:
		if o == e or o.hp <= 0 or o.trouble != "" or o.yielded != "" or not Storeys.together(e, o): continue
		var v := o.position - e.position
		if v.length() > e.r + o.r or v.dot(way) <= 0: continue
		if h[2] != null and o.has_meta("hurled") and is_same(o.get_meta("hurled")[2], h[2]): continue
		_blow(e, h[1] / 2)
		_blow(o, h[1] / 2)
		e.kx *= .35
		e.ky *= .35
		e.remove_meta("hurled")
		return


static func _blow(e: Enemy, share: float) -> void:
	if Run.time - float(e.get_meta("crashed", -9.0)) < REST: return
	e.set_meta("crashed", Run.time)
	Combat.deal(e, e.max * share * (.5 if e.tier == "boss" else 1.0), Color("#e8dcc0"), true)
	Run.ring(e.x, e.y, e.r + 12, Color("#e8dcc0"), .25)
	Run.shake = maxf(Run.shake, .12)

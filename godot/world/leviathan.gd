class_name Leviathan
## The fish of water's aura (v0.215, docs/auras.md): it swims round and round under the lake, and every second it leaps at whoever you aim at.
## All its places are from the middle of the lake, which goes with you. {p, h (where it looks), trail (where its head has been, the newest first), next (when it bites), leap ({on, p, a, t (till it bites), hit}), from}

const SPEED := 4.3 * AuraData.SQ      # (a lap in three seconds)
const LEAPS := .4                     # (out of the water before it bites, and after)
const FALLS := .36
const LONG := 3.0 * AuraData.SQ


static func make(_w: Dictionary) -> Dictionary:
	var a := Run.rand() * TAU
	return {"p": Vector2.from_angle(a) * AuraData.KINDS.water.ring, "h": a + PI / 2, "trail": [], "next": 1.0, "leap": {}, "from": {}}


## Out of the water? Then it is not seen under it.
static func out(f: Dictionary) -> bool: return not f.leap.is_empty() and f.leap.t < LEAPS


static func swim(w: Dictionary, d: Dictionary, dt: float) -> void:
	var f: Dictionary = w.s.fish
	var z := maxf(1, Auras.pace(w))      # (in a hurry it leaps faster too)
	f.next -= dt * Auras.pace(w)
	if f.leap.is_empty() and f.next < LEAPS + .24:
		var on := _prey(w, d)
		if on != null:
			var a: float = (on.position - w.o - f.p).angle() if (on.position - w.o).distance_to(f.p) > 20 else f.h
			f.leap = {"on": on, "p": on.position - w.o, "a": a, "t": maxf(f.next, .05), "hit": false}
			f.from = {"p": f.p, "h": f.h, "t": maxf(.02, f.leap.t - LEAPS)}
		else: f.next = maxf(f.next, LEAPS + .02)
	if not f.leap.is_empty():
		var l: Dictionary = f.leap
		l.t -= dt * z
		if not l.hit:
			if Auras._here(l.on): l.p = l.on.position - w.o
			if l.t <= 0:
				l.hit = true
				f.next = d.every + l.t
				if Auras._here(l.on) and l.on.position.distance_to(w.o) < w.R + AuraData.SQ + l.on.r: Auras.bitten(w, d, l.on)
				Auras._mark(w, "foam", l.p + w.o, .5)
				Sound.play("hit_water", l.p + w.o, 1, .8)
		# (under the water, in a bend, to where it comes out)
		var way := Vector2.from_angle(l.a)
		var out_at: Vector2 = l.p - way * SPEED * LEAPS
		if l.t > LEAPS:
			var u: float = 1 - clampf((l.t - LEAPS) / f.from.t, 0, 1)
			var go: float = f.from.p.distance_to(out_at)
			f.p = f.from.p.bezier_interpolate(f.from.p + Vector2.from_angle(f.from.h) * go * .35, out_at - way * go * .35, out_at, u)
		else: f.p = l.p - way * SPEED * l.t
		f.h = l.a
		if l.t <= -FALLS: f.leap = {}
	else:
		# round and round, back to its own ring if it has left it
		var r: float = f.p.length()
		var to: float = f.p.angle() + PI / 2 + clampf((r - d.ring) / 40, -1.1, 1.1)
		f.h = rotate_toward(f.h, to, 4.2 * dt)
		f.p += Vector2.from_angle(f.h) * SPEED * dt
	if f.trail.is_empty() or f.trail[0].distance_to(f.p) > 4:
		f.trail.push_front(f.p)
		if f.trail.size() > 60: f.trail.pop_back()


## Whoever is nearest to where you aim; if there is nobody about there, whoever is nearest to you.
static func _prey(w: Dictionary, d: Dictionary) -> Enemy:
	var L := Auras.them(w, w.R, false)
	if L.is_empty(): return null
	var near := L.filter(func(e): return e.position.distance_to(w.aim) < d.aims + e.r)
	var to: Vector2 = w.aim if not near.is_empty() else w.o
	if not near.is_empty(): L = near
	var best: Enemy = L[0]
	for e in L: if e.position.distance_to(to) - e.r < best.position.distance_to(to) - best.r: best = e
	return best


## Where its back is, from its head to its tail.
static func spine(f: Dictionary, n := 15) -> Array:
	var out_ := [f.p]
	var step := LONG / (n - 1)
	var last: Vector2 = f.p
	var i := 0
	var left := step
	while out_.size() < n:
		if i >= f.trail.size():
			var b: Vector2 = Vector2.from_angle(f.h + PI) if out_.size() < 2 else (out_[-1] - out_[-2]).normalized()
			last = out_[-1]
			out_.append(last + b * step)
			continue
		var q: Vector2 = f.trail[i]
		var far := last.distance_to(q)
		if far < left:
			left -= far
			last = q
			i += 1
		else:
			last = last.lerp(q, left / maxf(far, .01))
			out_.append(last)
			left = step
	return out_

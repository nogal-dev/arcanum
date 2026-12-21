class_name Effects
extends Node2D
## Draws the spell objects in Run's lists, in the browser's order (draw() in render.ts):
## the GROUND layer under the creatures (telegraphs, traps, ground zones, summons), the AIR layer over them (waves,
## projectiles, rings and lines, aura, orbs, shield), and the TEXT layer over everything (floating numbers and words).

enum Layer { GROUND, AIR, TEXT }

var layer := Layer.GROUND


static func hh(n: float) -> float:
	var v := sin(n * 12.9898) * 43758.5453
	return v - floorf(v)


static func C(el: String) -> Color: return Color(MagicData.ELEMENTS[el].c) if el != "" else Combat.PLAIN


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	match layer:
		Layer.GROUND: _ground()
		Layer.AIR: _air()
		Layer.TEXT: _text()


func _ring_line(at: Vector2, r: float, c: Color, w: float) -> void: draw_arc(at, r, 0, TAU, maxi(24, int(r / 3)), c, w, true)


func _dashed_circle(at: Vector2, r: float, c: Color, w: float, dash: float, gap: float) -> void:
	var n := maxi(6, int(TAU * r / (dash + gap)))
	var step := TAU / n
	var on := step * dash / (dash + gap)
	for i in n: draw_arc(at, r, i * step, i * step + on, 4, c, w, true)


func _ground() -> void:
	var t_now := Run.time
	for t in Run.TE:
		var c := C(t.el)
		var p: float = 1 - t.t / t.total
		var col := Color(c, .18 + .25 * p)
		if t.kind == "line": draw_line(Vector2(t.x, t.y), Vector2(t.x2, t.y2), col, t.w * 2, true)
		elif t.kind == "ring": draw_circle(Vector2(t.x, t.y), t.r, col)
		else: _dashed_circle(Vector2(t.x, t.y), t.r, col, 2, 5, 6)
	for r in Run.TR:
		var c := C(r.el)
		var at := Vector2(r.x, r.y)
		_dashed_circle(at, r.r, c, 2, 3 if r.trap else 7, 7 if r.trap else 5)
		draw_circle(at, r.r, Color(c, .25 if r.team == "enemy" else .15))
	for z in Run.ZN:
		var fade := clampf(minf(z.t / .15, (z.life - z.t) / .4), 0, 1)
		var c := C(z.el)
		var at := Vector2(z.x, z.y)
		match z.kind:
			"whirl":
				draw_circle(at, z.r, Color(40 / 255.0, 110 / 255.0, 200 / 255.0, .18 * fade))
				for i in 3:
					var a := t_now * 5 + i * 2.1
					draw_arc(at, z.r * (.35 + i * .22), a, a + 2.2, 16, Color(c, fade), 3, true)
			"cloud":
				for i in 9:
					var a := i * .7 + t_now * .8
					var rr: float = z.r * (.25 + .5 * hh(i + 3))
					draw_circle(at + Vector2(cos(a), sin(a)) * rr, z.r * .45, Color(216 / 255.0, 190 / 255.0, 128 / 255.0, .42 * fade))
			"ice":
				draw_circle(at, z.r, Color(200 / 255.0, 236 / 255.0, 1, .42 * fade))
				_ring_line(at, z.r, Color(1, 1, 1, .8 * fade), 2)
				for i in 6:
					var a := hh(i + z.x) * TAU
					draw_line(at, at + Vector2(cos(a), sin(a)) * z.r * .9, Color(1, 1, 1, .8 * fade), 1.2, true)
			"seed":
				if not z.get("sprout", false):
					draw_circle(at, 6, Color(c, fade))
					_ring_line(at, maxf(1, z.r * (z.t / .7)), Color(c, fade), 2)
				else:
					for i in 9:
						var a := i / 9.0 * TAU + hh(i + 9)
						var L: float = z.r * (.6 + .4 * hh(i + 2))
						var mid := at + Vector2(cos(a + .5), sin(a + .5)) * L * .5
						var end := at + Vector2(cos(a), sin(a)) * L
						var pts := PackedVector2Array()
						for s in 9:
							var u := s / 8.0
							pts.append(at.lerp(mid, u).lerp(mid.lerp(end, u), u))
						draw_polyline(pts, Color("#3f8a3a", fade), 4, true)
			"flame", "steamwall", "vines":
				var d := Vector2(z.x2 - z.x, z.y2 - z.y)
				var L := d.length() if d.length() > 0 else 1.0
				var n := maxi(3, roundi(L / 22))
				for i in n + 1:
					var f := float(i) / n
					var p := at + d * f
					if z.kind == "flame":
						var fl := .7 + .3 * sin(t_now * 9 + i * 1.7)
						var r := (9 + 6 * hh(i + 1)) * fl
						draw_circle(p, r * 1.6, Color(1, 120 / 255.0, 40 / 255.0, .55 * fade))
						draw_circle(p - Vector2(0, r * .3), r * .6, Color(1, 220 / 255.0, 120 / 255.0, .8 * fade))
					elif z.kind == "steamwall":
						var ph := fmod(t_now * .6 + hh(i), 1.0)
						draw_circle(p - Vector2(0, ph * 24), 12 + 10 * ph, Color(242 / 255.0, 214 / 255.0, 208 / 255.0, .4 * (1 - ph) * fade))
					else:
						var nrm := Vector2(-d.y, d.x) / L
						var wv := sin(i * 1.9) * 9
						draw_line(p - nrm * wv, p + d / n + nrm * wv, Color("#3f8a3a", fade), 3, true)
						draw_circle(p + nrm * wv, 2.5, Color("#7fbf5a", fade))
			"dust":
				for i in 6:
					var a := i * 1.05 + t_now * 1.2
					var rr: float = z.r * (.2 + .4 * hh(i + 3))
					draw_circle(at + Vector2(cos(a), sin(a)) * rr, z.r * (.35 + .25 * z.t / z.life), Color(220 / 255.0, 198 / 255.0, 140 / 255.0, .32 * fade))
			# left by the Trail rune (v0.69)
			"embers":
				draw_circle(at, z.r, Color(1, 110 / 255.0, 40 / 255.0, .16 * fade))
				for i in 10:
					var a := hh(i + 11) * TAU
					var rr: float = z.r * .85 * hh(i + 4)
					var fl := .6 + .4 * sin(t_now * 7 + i * 2.3)
					draw_circle(at + Vector2(cos(a), sin(a)) * rr, (5 + 4 * hh(i)) * fl, Color(1, 170 / 255.0, 60 / 255.0, .7 * fade))
			"mud":
				draw_circle(at, z.r, Color(92 / 255.0, 66 / 255.0, 40 / 255.0, .5 * fade))
				for i in 5:
					var a := hh(i + 21) * TAU
					draw_circle(at + Vector2(cos(a), sin(a)) * z.r * .55 * hh(i + 2), z.r * .18, Color(120 / 255.0, 90 / 255.0, 56 / 255.0, .6 * fade))
			"static":
				_ring_line(at, z.r, Color(c, .35 * fade), 1.5)
				for i in 4:
					var a := hh(i + floorf(t_now * 8)) * TAU
					var p1: Vector2 = at + Vector2(cos(a), sin(a)) * z.r * hh(i + 3)
					var p2: Vector2 = p1 + Vector2(cos(a + 1.7), sin(a + 1.7)) * 16
					draw_line(p1, p2, Color(c, fade), 2, true)
			"blades":
				for i in 9:
					var a := hh(i + 31) * TAU
					var p: Vector2 = at + Vector2(cos(a), sin(a)) * z.r * .85 * hh(i + 6)
					var d := Vector2(cos(a * 3), sin(a * 3)) * 7
					draw_colored_polygon(PackedVector2Array([p - d, p + Vector2(-d.y, d.x) * .4, p + d * 1.4]), Color(c.lightened(.2), .85 * fade))
			"puff", "steam":
				for i in 8:
					var ph := fmod(t_now * .5 + i / 8.0, 1.0)
					var a := hh(i + 5) * TAU
					var rr: float = z.r * .6 * hh(i + 7)
					draw_circle(at + Vector2(cos(a) * rr, sin(a) * rr - ph * 30), z.r * (.3 + .25 * ph), Color(242 / 255.0, 214 / 255.0, 208 / 255.0, .45 * (1 - ph) * fade))
	for s in Run.SU:
		var c := C(s.el)
		var at := Vector2(s.x, s.y)
		if s.kind == "tornado":
			for i in 3: _ring_line(at, 16 + i * 14 + fmod(t_now * 40, 14), c, 2)
		else:
			draw_circle(at, 9, c)
			draw_rect(Rect2(at + Vector2(-2, 6), Vector2(4, 10)), Color("#2d5a2c"))


func _air() -> void:
	for w in Run.WV:
		var width: float = w.w * (1 + w.dist / 300 if w.grow else 1.0)
		var dir := Vector2(w.dx, w.dy)
		var nrm := Vector2(-w.dy, w.dx)
		var at := Vector2(w.x, w.y)
		var a := at + nrm * width
		var ctl := at + dir * 18
		var b := at - nrm * width
		var pts := PackedVector2Array()
		for s in 13:
			var u := s / 12.0
			pts.append(a.lerp(ctl, u).lerp(ctl.lerp(b, u), u))
		draw_polyline(pts, Color(C(w.el), .85), 6, true)
	# the Forgemother's circling orbs
	for o in Run.EO:
		var c := C(o.el)
		draw_circle(Vector2(o.x, o.y), 16, Color(c, .35))
		draw_circle(Vector2(o.x, o.y), 9, c)
	for p in Run.PR:
		var c := C(p.el)
		draw_circle(Vector2(p.x, p.y), p.r + 5, Color(c, .3))
		draw_circle(Vector2(p.x, p.y), p.r, c)
	for f in Run.FX:
		var a: float = f.t / f.life
		var c := Color(f.c, f.c.a * a)
		if f.type == "ring": _ring_line(Vector2(f.x, f.y), maxf(.5, f.r * (1.1 - a * .3)), c, 4)
		else: draw_line(Vector2(f.x, f.y), Vector2(f.x2, f.y2), c, f.w, true)
	var P := Run.P
	if P == null: return
	if Run.aura.r > 0:
		var c := C(Run.aura.el)
		var ac: Vector2 = Run.aura.at if Run.aura.get("at") != null else P.position
		draw_circle(ac, Run.aura.r, Color(c, .12 + .05 * sin(Run.time * 8)))
		_ring_line(ac, Run.aura.r, Color(c, .6), 2)
	for o in Run.orbs:
		var c := C(o.el)
		draw_circle(Vector2(o.x, o.y), o.r + 5, Color(c, .3))
		draw_circle(Vector2(o.x, o.y), o.r, c)
	var s := Run.shield
	if s.t > 0:
		var c := C(s.el)
		var perfect: bool = s.age <= .2
		var al := minf(1, s.t / .1) * (1.0 if perfect else .8)
		draw_arc(P.position, s.R, s.ang - s.half, s.ang + s.half, 24, Color(c, al * .25), 22, true)
		draw_arc(P.position, s.R, s.ang - s.half, s.ang + s.half, 24, Color(c, al), 9 if perfect else 6, true)
		if perfect: draw_arc(P.position, s.R, s.ang - s.half, s.ang + s.half, 24, Color.WHITE, 2, true)


func _text() -> void:
	if Run.quiet: return
	for t in Run.TX:
		if not Save.settings.get("dmgNumbers", true) and t.s.is_valid_int(): continue
		# a critical number a size bigger per tier (critical, overcrit, double overcrit)
		var size: int = 19 if t.big else 14 + [0, 4, 9, 13][mini(int(t.get("tier", 0)), 3)]
		Look.wtext(self, Look.BODY_BOLD, size, tr(t.s), Vector2(t.x, t.y), Color(t.c, minf(1, t.t * 2)), 4)

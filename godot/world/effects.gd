class_name Effects
extends Node2D
## Draws the spell objects in Run's lists, in the browser's order (draw() in render.ts):
## the GROUND layer under the creatures (telegraphs, traps, ground zones, summons), the AIR layer over them (waves,
## projectiles, rings and lines, aura, orbs, shield), and the TEXT layer over everything (floating numbers and words).

enum Layer { GROUND, AIR, OVER, TEXT }

var layer := Layer.GROUND


static func hh(n: float) -> float:
	var v := sin(n * 12.9898) * 43758.5453
	return v - floorf(v)


static func C(el: String) -> Color: return Color(MagicData.ELEMENTS[el].c) if el != "" else Combat.PLAIN


func _init() -> void: texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS      # (the orbs' pictures are drawn small)
func _ready() -> void: if layer < Layer.OVER: OrbFX.on(self).square(OrbFX.FLAME, "fire", Vector2.ZERO, .5, 0, 0, 0, 0)      # (nobody sees it: the graphics card gets it ready as the game opens, not at the first spell)
func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	match layer:
		Layer.GROUND: _ground()
		Layer.AIR: _air()
		Layer.OVER:      # (over you: what has you in its teeth)
			for f in Run.FX: if f.type == "maw" and _on_view(f.tr): MarshArt.maw(self, f, true)
		Layer.TEXT: _text()


func _ring_line(at: Vector2, r: float, c: Color, w: float) -> void: draw_arc(at, r, 0, TAU, maxi(24, int(r / 3)), c, w, true)


func _dashed_circle(at: Vector2, r: float, c: Color, w: float, dash: float, gap: float) -> void:
	var n := maxi(6, int(TAU * r / (dash + gap)))
	var step := TAU / n
	var on := step * dash / (dash + gap)
	for i in n: draw_arc(at, r, i * step, i * step + on, 4, c, w, true)


## On the ground, or on a floor of a house that you can see from where you are.
static func _on_view(q: Dictionary) -> bool: return not Storeys.on() or Storeys.shows(int(q.get("storey", 0)), Vector2(q.x, q.y))


func _ground() -> void:
	var t_now := Run.time
	var fx := OrbFX.on(self)
	for p in Run.PR: if p.get("form", "") == "orb" and p.get("look", "") == "": Shade.disc(self, Vector2(p.x + 4, p.y + 9), p.r + 3, .55)
	for f in Run.FX:
		if f.type == "maw":
			if _on_view(f.tr): MarshArt.maw(self, f, false)
		elif f.type == "drip":
			if _on_view(f.tr): ForgeFoes.drip(self, f)
		elif f.type == "blot":
			if _on_view(f.tr): WaterFoes.blot(self, f)
		elif f.type == "ripple":
			if _on_view(f.tr): WaterFoes.ripple(self, f)
		else: fx.ground(f)
	for t in Run.TE:
		if not _on_view(t): continue
		var c := C(t.el)
		var p: float = 1 - t.t / t.total
		var col := Color(c, .18 + .25 * p)
		if t.kind == "line": draw_line(Vector2(t.x, t.y), Vector2(t.x2, t.y2), col, t.w * 2, true)
		elif t.kind == "ring": draw_circle(Vector2(t.x, t.y), t.r, col)
		else: _dashed_circle(Vector2(t.x, t.y), t.r, col, 2, 5, 6)
	for r in Run.TR:
		if not _on_view(r) or r.get("look", "") == "maw": continue
		TrapFX.waiting(fx, r, t_now)
	for w in Run.SPRUNG: if _on_view(w): TrapFX.ground(fx, w, t_now)
	for w in Run.NOVAS: NovaFX.ground(fx, w, t_now)
	for z in Run.ZN:
		if not _on_view(z): continue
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
			"dust", "puff": fx.zone(z, t_now, false)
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
			"steam":
				for i in 8:
					var ph := fmod(t_now * .5 + i / 8.0, 1.0)
					var a := hh(i + 5) * TAU
					var rr: float = z.r * .6 * hh(i + 7)
					draw_circle(at + Vector2(cos(a) * rr, sin(a) * rr - ph * 30), z.r * (.3 + .25 * ph), Color(242 / 255.0, 214 / 255.0, 208 / 255.0, .45 * (1 - ph) * fade))
	for s in Run.SU:
		if not _on_view(s): continue
		var c := C(s.el)
		var at := Vector2(s.x, s.y)
		if s.kind == "tornado":
			for i in 3: _ring_line(at, 16 + i * 14 + fmod(t_now * 40, 14), c, 2)
		else:
			draw_circle(at, 9, c)
			draw_rect(Rect2(at + Vector2(-2, 6), Vector2(4, 10)), Color("#2d5a2c"))


func _air() -> void:
	var fx := OrbFX.on(self)
	for z in Run.ZN: if z.kind in ["dust", "puff"] and _on_view(z): fx.zone(z, Run.time, true)
	for w in Run.SPRUNG: if _on_view(w): TrapFX.top(fx, w, Run.time)
	for w in Run.NOVAS: NovaFX.top(fx, w, Run.time)
	Natures.draw(self)
	Foretell.draw(self)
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
		var wt := _tier_of(w)
		if wt > 0: draw_polyline(pts, Color(rim(w.el), .9), 11, true)
		draw_polyline(pts, Color(C(w.el), .85), 6, true)
		if wt >= 2: _motes_on(pts, w.el, wt, Run.time)
	# the Forgemother's circling orbs
	for o in Run.EO:
		var c := C(o.el)
		draw_circle(Vector2(o.x, o.y), 16, Color(c, .35))
		draw_circle(Vector2(o.x, o.y), 9, c)
	for p in Run.PR:
		var m = p.get("mods")
		var tier: int = int(m.get("tier", 0)) if m is Dictionary and p.get("team", "player") != "enemy" else 0
		if p.get("look", "") == "fist": StoneArt.fist(self, Vector2(p.x, p.y), p.r, Run.time * 13)
		elif p.get("look", "") == "light": MarshArt.light(self, Vector2(p.x, p.y), p.r, Vector2(p.vx, p.vy))
		elif p.get("look", "") == "ink": WaterFoes.ink(self, Vector2(p.x, p.y), p.r, Vector2(p.vx, p.vy))
		else: orb(self, Vector2(p.x, p.y), p.r, p.el, tier, Run.time + hh(p.x * .01), p.get("form", ""), Vector2(p.vx, p.vy), p.get("gone", 999.0))
	for f in Run.FX:
		if f.type in ["maw", "drip", "blot", "ripple"]: continue
		if f.type == "arrow":
			if _on_view(f.tr): MarshArt.arrow(self, f)
			continue
		if f.type in ["burst", "leap"]:
			fx.top(f, Run.time)
			continue
		var a: float = f.t / f.life
		var c := Color(f.c, f.c.a * a)
		var ft: int = int(f.get("tier", 0))
		if f.type == "ring":
			var rr := maxf(.5, f.r * (1.1 - a * .3))
			# a ring still spreading is drawn anew each step: its rim stays thin and its sparks wait for the full ring
			var spreading: bool = f.life <= .1
			if ft > 0: _ring_line(Vector2(f.x, f.y), rr, Color(rim(f.el), a * (.5 if spreading else 1.0)), 5.0 if spreading else 8.0)
			_ring_line(Vector2(f.x, f.y), rr, c, 4)
			if ft >= 2 and rr > 12 and not spreading:
				var n := clampi(int(rr / 16), 6, 28)
				var pts := PackedVector2Array()
				for i in n + 1: pts.append(Vector2(f.x, f.y) + Vector2(cos(i * TAU / n + Run.time * 2), sin(i * TAU / n + Run.time * 2)) * rr)
				_motes_on(pts, f.el, ft, Run.time, a)
		else:
			var p1 := Vector2(f.x, f.y)
			var p2 := Vector2(f.x2, f.y2)
			if ft > 0: draw_line(p1, p2, Color(rim(f.el), a), f.w + 5, true)
			draw_line(p1, p2, c, f.w, true)
			if ft >= 2: _motes_on(PackedVector2Array([p1, p2]), f.el, ft, Run.time, a)
	var P := Run.P
	if P == null: return
	if Run.aura.r > 0:
		var c := C(Run.aura.el)
		var ac: Vector2 = Run.aura.at if Run.aura.get("at") != null else P.position
		draw_circle(ac, Run.aura.r, Color(c, .12 + .05 * sin(Run.time * 8)))
		var at_: int = int(Run.aura.get("tier", 0))
		if at_ > 0: _ring_line(ac, Run.aura.r, Color(rim(Run.aura.el), .8), 5)
		_ring_line(ac, Run.aura.r, Color(c, .6), 2)
		if at_ >= 2:
			var pts := PackedVector2Array()
			for i in 17: pts.append(ac + Vector2(cos(i * TAU / 16 + Run.time), sin(i * TAU / 16 + Run.time)) * Run.aura.r)
			_motes_on(pts, Run.aura.el, at_, Run.time)
	for o in Run.orbs: orb(self, Vector2(o.x, o.y), o.r, o.el, int(o.get("tier", 0)), Run.time + o.x * .01, "")
	var s := Run.shield
	if s.t > 0:
		var c := C(s.el)
		var perfect: bool = s.age <= .2
		var al := minf(1, s.t / .1) * (1.0 if perfect else .8)
		draw_arc(P.position, s.R, s.ang - s.half, s.ang + s.half, 24, Color(c, al * .25), 22, true)
		var st := _tier_of(s)
		if st > 0: draw_arc(P.position, s.R, s.ang - s.half, s.ang + s.half, 24, Color(rim(s.el), al), (9 if perfect else 6) + 5, true)
		draw_arc(P.position, s.R, s.ang - s.half, s.ang + s.half, 24, Color(c, al), 9 if perfect else 6, true)
		if perfect: draw_arc(P.position, s.R, s.ang - s.half, s.ang + s.half, 24, Color.WHITE, 2, true)


## A critical cast looks different from the gem on (v0.76, owner's idea): each element has a second shade, its rim; a
## critical wears the rim, an overcrit adds a pulsing halo and sparks that circle it, a double overcrit a second ring
## of sparks turning the other way and a flare behind.
const RIM := {"fire": "#d0202a", "steel": "#4d6f9e", "earth": "#7a4a20", "plant": "#2c8a3a", "water": "#1640b8",
	"frost": "#ffffff", "wind": "#7fcfc4", "lightning": "#a87cff", "steam": "#d9707e", "sand": "#b07a2a"}


static func rim(el: String) -> Color: return Color(RIM.get(el, "#ffffff"))


## The orbs that are something solid have a picture (assets/spells/fly-*): these look where they go, these turn on themselves (how fast).
## The rest are effects (v0.160, OrbFX).
const LOOKS := ["plant", "frost"]
const SPINS := {"steel": 26.0, "earth": 7.0}
static var _fly := {}


static func flying(el: String) -> Texture2D:
	if not _fly.has(el):
		var path := "res://assets/spells/fly-%s.png" % el
		_fly[el] = load(path) if ResourceLoader.exists(path) else null
	return _fly[el]


static func orb(ci: CanvasItem, at: Vector2, r: float, el: String, tier: int, t: float, form := "orb", way := Vector2.RIGHT, gone := 999.0, xf := Transform2D.IDENTITY) -> void:
	var c := C(el)
	var fx := form == "orb" and OrbFX.ELS.has(el)
	var pic := flying(el) if fx and not OrbFX.on(ci).fly(at, r, el, tier, t, way, gone, xf) else null
	if fx and pic == null and tier <= 0: return
	if tier <= 0:
		if pic != null:
			ci.draw_circle(at, r + 7, Color(c, .22), true, -1, true)
			_orb_pic(ci, pic, at, r, el, way)
			return
		ci.draw_circle(at, r + 5, Color(c, .3))
		ci.draw_circle(at, r, c)
		return
	var k := rim(el)
	if tier >= 3:
		# the flare: four long points behind, turning slowly
		for i in 4:
			var a := t * .8 + i * PI / 2
			var d := Vector2(cos(a), sin(a))
			var n := d.orthogonal() * r * .35
			ci.draw_colored_polygon(PackedVector2Array([at + n, at + d * r * 3.2, at - n]), Color(c.lightened(.5), .55))
	if tier >= 2:
		var pulse := .5 + .5 * sin(t * 10)
		ci.draw_circle(at, r * (2.1 + .35 * pulse), Color(k, .18 + .12 * pulse))
	if fx and pic == null: pass      # (its rim follows its outline, OrbFX)
	elif pic != null:
		ci.draw_circle(at, r + 11, Color(c, .3), true, -1, true)
		ci.draw_circle(at, r + 7.5, k, true, -1, true)
		_orb_pic(ci, pic, at, r, el, way)
	else:
		ci.draw_circle(at, r + 7, Color(c, .38))
		ci.draw_circle(at, r + 2.5, k)
		ci.draw_circle(at, r, c)
		ci.draw_circle(at - Vector2(r, r) * .25, r * .45, Color(c.lightened(.6), .9))
	if tier >= 2: _sparks(ci, at, r * 1.8, 5, t * 5, k, c, el if motes else "")
	if tier >= 3: _sparks(ci, at, r * 2.5, 7, -t * 3.5, c.lightened(.4), k, el if motes else "")


static func _orb_pic(ci: CanvasItem, pic: Texture2D, at: Vector2, r: float, el: String, way: Vector2) -> void:
	var turn := way.angle() + PI / 2 if LOOKS.has(el) else fmod(Run.time * SPINS.get(el, 0.0), TAU)
	var s := (r + 5) * 2.4
	# (in the menus this may be drawn inside a turned and scaled canvas: the turn is made here, corner by corner)
	var pts := PackedVector2Array()
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: pts.append(at + q.rotated(turn) * s / 2)
	ci.draw_primitive(pts, PackedColorArray([Color.WHITE]), PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), pic)


static func _tier_of(o: Dictionary) -> int:
	var m = o.get("mods")
	return int(m.get("tier", 0)) if m is Dictionary and o.get("team", "player") != "enemy" else 0


## The element's sparks strung along a path (a lance, a ring, a wave), drifting along it; more for a double overcrit.
func _motes_on(pts: PackedVector2Array, el: String, tier: int, t: float, a := 1.0) -> void:
	var L := 0.0
	for i in pts.size() - 1: L += pts[i].distance_to(pts[i + 1])
	if L < 1: return
	var gap := 30.0 if tier >= 3 else 44.0
	var k := rim(el)
	var c := C(el)
	var s := fposmod(t * 40, gap)
	var j := 0
	while s < L:
		var u := s
		for i in pts.size() - 1:
			var seg := pts[i].distance_to(pts[i + 1])
			if u <= seg:
				var d := (pts[i + 1] - pts[i]) / maxf(seg, .001)
				var side := d.orthogonal() * (5.0 if j % 2 == 0 else -5.0)
				_mote(self, pts[i] + d * u + side, side.normalized(), el, Color(k if j % 2 == 0 else c.lightened(.3), a), Color(k, a), j)
				break
			u -= seg
		s += gap
		j += 1


## Sparks in the element's own shape (sheet B) or plain dots (sheet A).
static var motes := true


static func _sparks(ci: CanvasItem, at: Vector2, R: float, n: int, a0: float, fill: Color, edge: Color, el: String) -> void:
	for i in n:
		var a := a0 + i * TAU / n
		var p := at + Vector2(cos(a), sin(a)) * R
		var d := Vector2(cos(a), sin(a))
		if el == "": 
			ci.draw_circle(p, 3.2, edge)
			ci.draw_circle(p, 2.2, fill)
		else: _mote(ci, p, d, el, fill, edge, i)


## One spark shaped by its element: flames lick outward, drops fall, shards glint, leaves turn, bolts crackle.
static func _mote(ci: CanvasItem, p: Vector2, d: Vector2, el: String, fill: Color, edge: Color, i: int) -> void:
	var n := d.orthogonal()
	var poly := func(pts: Array, col: Color) -> void:
		var pv := PackedVector2Array(pts)
		ci.draw_colored_polygon(pv, col)
		pv.append(pv[0])
		ci.draw_polyline(pv, Color(edge, .9), 1.0, true)
	match el:
		"fire":
			poly.call([p - n * 2.6, p + d * 6.5, p + n * 2.6, p - d * 2.2], fill)
		"water":
			ci.draw_circle(p, 2.6, fill)
			poly.call([p - n * 2.2 - d * .5, p - d * 5.5, p + n * 2.2 - d * .5], fill)
		"frost":
			poly.call([p + d * 5, p + n * 1.8, p - d * 3, p - n * 1.8], fill)
		"wind":
			ci.draw_arc(p, 4.5, atan2(d.y, d.x) + .4, atan2(d.y, d.x) + 2.4, 8, fill, 2.0, true)
		"earth":
			var pts := []
			for k in 5: pts.append(p + Vector2(cos(k * 1.26 + i), sin(k * 1.26 + i)) * (2.4 + hh(k + i) * 1.6))
			poly.call(pts, fill)
		"steel":
			poly.call([p + d * 6.5, p + n * 1.3, p - d * 3.5, p - n * 1.3], fill)
		"plant":
			poly.call([p + d * 5, p + n * 2.6 + d * 1, p - d * 3, p - n * 2.6 + d * 1], fill)
		"lightning":
			ci.draw_polyline(PackedVector2Array([p - d * 4 + n * 2, p + n * -2, p + d * 1 + n * 2, p + d * 5 - n * 1]), fill, 2.0, true)
		"steam":
			ci.draw_circle(p, 3.4, Color(fill, .6))
			ci.draw_circle(p + n * 2.5 + d, 2.4, Color(fill, .6))
		"sand":
			for k in 3: ci.draw_circle(p + (n * (k - 1) * 2.4) + d * (k % 2) * 1.5, 1.4, edge)
		_:
			ci.draw_circle(p, 3.2, edge)
			ci.draw_circle(p, 2.2, fill)


func _text() -> void:
	if Run.quiet: return
	for t in Run.TX:
		if not Save.settings.get("dmgNumbers", true) and t.s.is_valid_int(): continue
		# a critical number a size bigger per tier (critical, overcrit, double overcrit)
		var size: int = 19 if t.big else 14 + [0, 4, 9, 13][mini(int(t.get("tier", 0)), 3)]
		Look.wtext(self, Look.BODY_BOLD, size, tr(t.s), Vector2(t.x, t.y), Color(t.c, minf(1, t.t * 2)), 4)

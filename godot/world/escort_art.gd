class_name EscortArt
## What Escort draws (v0.174): the cart, its horse and whoever drives, from the Cartographer's pieces (tools/carto/pieces.cjs); the load, and what
## happens to it.

const S := 48.0 / 64.0

static var _tex := {}
static func pic(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://assets/" + n)
	return _tex[n]


static func _put(v: Node2D, t: Texture2D, p: Vector2, a: float, k: float, tone := Color.WHITE) -> void:
	v.draw_set_transform(p, a, Vector2.ONE * k)
	v.draw_texture(t, -t.get_size() / 2, tone)
	v.draw_set_transform(Vector2.ZERO)


static func _shadow(v: Node2D, t: Texture2D, p: Vector2, a: float, k: float) -> void:
	var size := t.get_size() * k
	Shade.tex(v, t, Transform2D(a, p + Vector2(5, 9)), Rect2(-size / 2, size))


static func draw(v: Node2D) -> void:
	var w := Escort.w
	var c := Escort.here()
	var h := Escort.horse()
	var a: float = w.a + PI / 2
	# (at a walk the horse sways from one side to the other)
	var step := sin(w.s * .16) * .045 if w.get("moving", false) else 0.0
	var ha: float = w.ha + PI / 2 + step
	var cart := pic("road/cart.webp")
	var horse := pic("road/horse.webp")
	_shadow(v, cart, c, a, S)
	_shadow(v, horse, h, ha, S)
	for l in w.loose: Shade.disc(v, l.p + Vector2(3, 5 + minf(14, l.v.length() * .05)), 13)
	for l in w.loose: _thing(v, l.p, l.a, l.i, l.v.length())
	_put(v, cart, c, a, S)
	_put(v, horse, h, ha, S)
	for i in w.slots:
		_thing(v, Escort.slot(i), a, i, -1.0)
		if w.fire.has(i): _burning(v, Escort.slot(i), float(w.fire[i]) / EscortData.LASTS, i)
	var who := pic("people/town/%s.png" % w.c.who)
	v.draw_set_transform(Escort.seat(), a, Vector2.ONE * Player.SPR)
	v.draw_texture(who, Vector2(-71, -72))
	v.draw_set_transform(Vector2.ZERO)
	# a lantern on its post, at night
	var lamp := c + Vector2(24, -50).rotated(a)
	v.draw_circle(lamp, 5, Color("#1d140c"), true, -1, true)
	v.draw_circle(lamp, 3.4, EscortData.LAMP[0] if Daytime.night() else Color("#8f8468"), true, -1, true)
	for q in w.off: _off(v, q)


## One of the six: a sack, a barrel, a bolt of cloth. fly: how fast the wind has it (-1 in the cart).
static func _thing(v: Node2D, p: Vector2, a: float, i: int, fly: float) -> void:
	match Escort.w.c.load:
		"sack": _put(v, pic("ash/sack.webp"), p, a + (i * 1.7 if fly >= 0 else (i % 2 - .5) * .5), S * .82)
		"barrel": _put(v, pic("road/barrel.webp"), p, a + i, S * .68)
		_:
			var c := Color(EscortData.COLOURS[i % 6])
			if fly < 0: return _bolt(v, p, a, c)
			_cloth(v, p, a, c, fly)


static func _bolt(v: Node2D, p: Vector2, a: float, c: Color) -> void:
	v.draw_set_transform(p, a)
	v.draw_rect(Rect2(-13, -8, 26, 17), Color("#1d140c"))
	v.draw_rect(Rect2(-11.4, -6.4, 22.8, 13.8), c)
	v.draw_rect(Rect2(-11.4, -6.4, 22.8, 4), c.lightened(.22))
	v.draw_rect(Rect2(-11.4, 4, 22.8, 3.4), c.darkened(.22))
	v.draw_line(Vector2(11.4, -1), Vector2(-11.4, -1), Color(c.darkened(.35), .6), 1.2, true)
	v.draw_set_transform(Vector2.ZERO)


## Undone and let go: a sheet that waves while it flies and lies in folds where it has caught.
static func _cloth(v: Node2D, p: Vector2, a: float, c: Color, fly: float) -> void:
	var wave := 3.0 + minf(9, fly * .035)
	var pts := PackedVector2Array()
	var t := Run.time * (9.0 if fly > 0 else 0.0)
	for i in 9: pts.append(Vector2(-26 + i * 6.5, -14 + wave * sin(i * .95 + t)))
	for i in 9: pts.append(Vector2(26 - i * 6.5, 14 + wave * sin((8 - i) * .95 + t + .7)))
	var x := Transform2D(a, p)
	var out := x * pts
	v.draw_colored_polygon(out, c)
	for k in 3:
		var fold := PackedVector2Array()
		for i in 5: fold.append(x * Vector2(-17 + k * 17 + 2.5 * sin(i * 1.4 + t), -9 + i * 5 + wave * sin((2.6 + k * 2.6) * .95 + t) * (1 - i * .1)))
		v.draw_polyline(fold, Color(c.darkened(.28), .8), 2.2, true)
	out.append(out[0])
	v.draw_polyline(out, Color("#1d140c"), 2, true)


static func _burning(v: Node2D, p: Vector2, k: float, i: int) -> void:
	Hearth._flame(v, p, 11 + 9 * k, i * 2.3)


## A barrel off the cart: it burns itself out where it falls.
static func _off(v: Node2D, q: Dictionary) -> void:
	var u := minf(1, q.t / .4)
	var p: Vector2 = q.from.lerp(q.p, u) + Vector2(0, -26 * sin(PI * u))
	var k := clampf((5 - q.t) / 1.5, 0, 1)
	v.draw_circle(q.p, 17 * u, Color(.07, .05, .05, .5 * k), true, -1, true)
	if q.t < 3 and not q.gone: _put(v, pic("road/barrel.webp"), p, q.t * 5 if u < 1 else 1.0, S * .68, Color(.45, .38, .35, minf(1, 3 - q.t)))
	Hearth._flame(v, p, (24 if not q.gone else 30) * minf(1, .5 + q.t * 2) * k, 1.0, k)


static func over(v: Node2D) -> void:
	if not Escort.on(): return
	var w := Escort.w
	for e in w.all:
		if Escort.carries(e): _thing(v, e.position + Vector2(-4, 0).rotated(e.rotation_face), e.rotation_face, e.get_meta("sack"), -1.0)
		elif e.get_meta("escort", "") == "spitters" and float(e.get_meta("swell", 0.0)) > 0:      # (it is about to)
			var k: float = e.get_meta("swell") / EscortData.SPITS[1]
			v.draw_circle(e.position + Vector2.from_angle(e.rotation_face) * (e.r + 4), 3 + 5 * k, Color("#ff8a2a"), true, -1, true)
			v.draw_circle(e.position + Vector2.from_angle(e.rotation_face) * (e.r + 4), 1.6 + 3 * k, Color("#ffe08a"), true, -1, true)
	for a in w.air:
		var to := Escort.slot(a.to)
		var p: Vector2 = a.from.lerp(to, a.t) + Vector2(0, -46 * sin(PI * a.t))
		Shade.disc(v, a.from.lerp(to, a.t), 5)
		Hearth._flame(v, p, 9, a.from.x)
	for i in w.held.size(): _thing(v, Run.P.position + Vector2(-6 - i * 7, 0).rotated(Run.P.facing()), Run.P.facing() + PI / 2, w.held[i], -1.0)


static func words(ci: CanvasItem) -> void:
	if not Escort.on() or Run.quiet: return
	var w := Escort.w
	if w.say_t > 0: TroubleLayer.bubble_on(ci, Escort.seat() + Vector2(0, -34), w.say, minf(1, w.say_t * 3))
	var k := Run.talk_to.trim_prefix("adv:")
	if Run.talk_to.begins_with("adv:") and EscortWords.P.has(k):
		Look.wtext(ci, Look.BODY, 14, Escort.T(EscortWords.P[k]).format({"key": Controls.prompt("interact"), "name": Escort.T(EscortWords.WHO[w.c.who].name)}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

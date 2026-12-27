class_name FavourArt
extends Node2D
## How the two favours look (v0.136): the string across the gap and what goes up along it; the grey grass; the goats out of their pen; the
## sledges with black stone and the hay cart; the loaf; and what stays of it all. Its pieces are the Cartographer's (v0.144.1).

const INK := Color("#1d1713")
var _up: Node2D
var _high: Node2D
var _words: Node2D


static func lay(zone: Zone) -> void:
	var v := FavourArt.new()
	v.name = "Favour"
	v.z_index = -1
	zone.add_child(v)


func _ready() -> void:
	_up = _layer(1, _draw_up)
	_high = _layer(7, _draw_high)
	_words = _layer(8, _draw_words)
	_words.visibility_layer = GameWorld.LABELS


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _here() -> bool: return get_parent() == Run.zone and Favour.on() and Run.P != null
func _seen(p: Vector2, r := 1300.0) -> bool: return Run.P.position.distance_to(p) < r
func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _up, _high, _words]: n.queue_redraw()


static func _r(i: float) -> float: return fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
static func _oval(c: Vector2, rx: float, ry: float, wob := 0.0, sd := 0.0) -> PackedVector2Array:
	var o := PackedVector2Array()
	for q in 22: o.append(c + Vector2(cos(TAU * q / 22) * rx, sin(TAU * q / 22) * ry) * (1 + wob * sin(q * 1.7 + sd) + wob * .6 * sin(q * 2.9 + sd * 2)))
	return o


func _draw() -> void:
	if not _here(): return
	var w := Favour.w
	var gap := Favour.part(2)
	if _seen(gap):
		if Favour.doing("wall"):
			_heap(Favour.sq(FavourData.HEAP))
			_string()
			for i in FavourData.PARTS: _part(i, Favour._d().parts[i][0], Favour._d().parts[i][1])
		elif w.ph == "work" and w.work.kind == "wall": _black(w.work.n / float(FavourData.WORK.wall.all))
		elif Favour.wall() == "black": _black(1.0)
		elif Favour.wall() != "":
			for i in Favour._d().parts.size(): _part(i, 1.0, Favour._d().parts[i][1])
	if w.ph == "work":
		for q in FavourData.WORK[w.work.kind].loads:
			if w.work.kind == "wall": _sledge(Favour.sq(q), .2 + float(q[0]) * .01, 6 - int(w.work.n / 2.0))
			else: _cart(Favour.sq(q), 7 - w.work.n)
		if w.work.kind == "hay": _hay(Favour.sq(FavourData.WORK.hay.to), w.work.n)
	elif Favour.together():
		for q in FavourData.SLEDGES: if _seen(Favour.sq(q)): _sledge(Favour.sq(q), -.35, 0)
		if _seen(Favour.sq(FavourData.HAY)): _hay(Favour.sq(FavourData.HAY), 6)
	if Favour.doing("pasture") and w.ph != "night" and _seen(Favour.sq(FavourData.PATCHES[1])): for g in w.grass: _patch(g)
	if Favour.cold() and _seen(Favour.sq(FavourData.FIELD)): _eaten()
	if w.ph == "work" and w.work.st in ["bread", "after"]: _bread(Favour.sq(FavourData.WORK[w.work.kind].loaf))
	if w.ph == "gather": _fire(Favour.sq(FavourData.MEET))


func _draw_up() -> void:
	if not _here(): return
	var w := Favour.w
	var at := Run.P.position
	for g in w.goats: if g.p.distance_to(at) < 1500: Herd.goat(_up, g.p, g.dir, 1.08 if g.i == HerdData.OLD else .96, 1.0, g.walk, true, g.i)
	if w.ph == "work" and w.work.kind == "wall" and Herd.out() > 0:      # (they pulled the sledges here)
		for i in 2:
			var p := Favour.sq(FavourData.WORK.wall.loads[i]) + Vector2(30, -52)
			Herd.goat(_up, p, 2.6 + .12 * sin(Run.time * .7 + i), 1.0, 1.0, 0.0, true, i)
	if w.ph == "night": _dog(Favour.sq(FavourData.DOG), w.dog)
	for id in w.help:
		var h: Dictionary = w.help[id]
		if h.leg == "bring" and h.m.standing():
			load_of(_up, "stone", h.m.position + Vector2.from_angle(h.m.look) * 21, .8 if id == "wat" else .5, h.m.look)


func _draw_high() -> void:
	if not _here(): return
	var w := Favour.w
	for it in w.items:
		if it.t < 0: continue
		var p: Vector2 = (it.p as Vector2).lerp(it.to, it.t) - Vector2(0, sin(it.t * PI) * 22)
		_high.draw_circle(p, 5 + 7 * sin(it.t * PI), Color(.72, .69, .66, .5 * sin(it.t * PI)))
	if w.ph != "work" or w.work.st != "chain": return
	var c: Array = FavourData.WORK[w.work.kind].chain
	for k in w.work.way:
		var i := mini(int(k), c.size() - 2)
		var u := smoothstep(.25, .8, k - i)
		var a := Favour.sq(c[i])
		var b := Favour.sq(c[i + 1]) if i + 1 < c.size() - 1 or w.work.kind == "hay" else Favour.dest()
		load_of(_high, "black" if w.work.kind == "wall" else "bale", a.lerp(b, u) - Vector2(0, sin(u * PI) * 16), .85, (b - a).angle())


func _draw_words() -> void:
	if not _here() or Run.quiet: return
	var w := Favour.w
	if Run.talk_to.begins_with("favour:"): Look.wtext(_words, Look.BODY, 14, tr(Favour.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 58 if Run.talk_to == "favour:bread" else -52), Color("#ffd76a"))
	if w.ph == "night" and w.ends < 0 and w.dog.wake > .03:
		var p := Favour.sq(FavourData.DOG) + Vector2(0, -44)
		_words.draw_arc(p, 11, 0, TAU, 28, Color(0, 0, 0, .55), 6, true)
		_words.draw_arc(p, 11, -PI / 2, -PI / 2 + TAU * w.dog.wake, 28, Color("#9fc4ff").lerp(Color("#ff7a5a"), w.dog.wake), 3.4, true)


# ---------------------------------------------------------------- the wall

func _heap(p: Vector2) -> void:
	var up := Favour.up() / float(FavourData.PARTS)
	AshArt.put(self, "pile-" + ("full" if up < .4 else "half" if up < .95 else "empty"), p, 0, 1.2, Color(1.9, 1.8, 1.62))


static func _stone(ci: CanvasItem, p: Vector2, r: float, sd: float, c: Color) -> void:
	var o := PackedVector2Array()
	var n := 7
	for i in n: o.append(p + Vector2.from_angle(TAU * i / n + _r(sd) * 3) * r * (.82 + .3 * _r(sd * 7 + i)))
	ci.draw_colored_polygon(o, c.darkened(.15 + .2 * _r(sd * 3)))
	var t := PackedVector2Array()
	for q in o: t.append(p + (q - p) * .66 - Vector2(1.4, 2))
	ci.draw_colored_polygon(t, c.lightened(.04 + .12 * _r(sd * 5)))
	o.append(o[0])
	ci.draw_polyline(o, INK, 2.2, true)


## A cord from peg to peg, where it is to go.
func _string() -> void:
	var e := Favour.ends_of(false)
	AshArt.put(self, "pegs", (e[0] + e[1]) / 2, (e[1] - e[0]).angle(), e[0].distance_to(e[1]) / (7 * 48))


## One stretch, so much of it up, of what it is made of.
func _part(i: int, k: float, el: String) -> void:
	if k <= .02: return
	var e := Favour.ends_of(false)
	var u: Vector2 = (e[1] - e[0]).normalized()
	var half: float = e[0].distance_to(e[1]) / FavourData.PARTS / 2
	_piece(Favour.part(i), u, half, k, el, i)


func _piece(c: Vector2, u: Vector2, half: float, k: float, el: String, i: int) -> void:
	var n := u.orthogonal()
	var t := FavourData.THICK * .5 * (.45 + .55 * k)
	var box := func(g: float) -> PackedVector2Array: return PackedVector2Array([c - u * (half + 1) - n * t * g, c + u * (half + 1) - n * t * g, c + u * (half + 1) + n * t * g, c - u * (half + 1) + n * t * g])
	var sh := PackedVector2Array()
	for q in box.call(1.0): sh.append(q + Vector2(6, 8) * k)
	if not el in ["stone", "black"]: draw_colored_polygon(sh, Color(0, 0, 0, .28))
	match el:
		"stone", "black":
			var q := PackedVector2Array([c - u * half - n * 80, c + u * half - n * 80, c + u * half + n * 80, c - u * half + n * 80])
			return AshArt.along(self, ("dry-" if el == "stone" else "slant-") + ("whole" if k > .7 else "half"), q, Color(1, 1, 1, minf(1, .3 + k)))
		"steel":
			draw_colored_polygon(box.call(.62), Color("#2a2f36"))
			draw_colored_polygon(box.call(.44), Color("#9aa7b4"))
			draw_line(c - u * half - n * t * .2, c + u * half - n * t * .2, Color("#dfe8f0"), 2.5, true)
			for b in 3: draw_circle(c + u * (b - 1) * half * .66, 2.4, Color("#4a535e"))
		"frost":
			draw_colored_polygon(box.call(.9), Color("#4f86a4"))
			for b in 7:
				var q := c + u * (b / 6.0 * 2 - 1) * half * .95
				var h := t * (.8 + .5 * _r(b + i * 5))
				draw_colored_polygon(PackedVector2Array([q - u * 9 - n * h * .7, q + n * h, q + u * 9 - n * h * .5, q - n * h]), Color("#bfe6f6") if b % 2 else Color("#92cbe4"))
		_:
			var tone := Color("#d9bb80") if el == "sand" else Color("#7d6248")
			var o := PackedVector2Array()
			for b in 20:
				var a := TAU * b / 20
				var v := u * cos(a) * (half + 7) + n * sin(a) * t
				o.append(c + v * (1 + .07 * sin(b * 2.3 + i * 2)))
			draw_colored_polygon(o, tone.darkened(.4))
			var o2 := PackedVector2Array()
			for q in o: o2.append(c + (q - c) * .82 - Vector2(1, 2))
			draw_colored_polygon(o2, tone)
			for b in 9: draw_circle(c + u * (_r(b + i) * 2 - 1) * half * .8 + n * (_r(b * 3 + i) * 2 - 1) * t * .55, 2 + 2 * _r(b * 5), tone.lightened(.12) if b % 2 else tone.darkened(.2))


## Slanted, and black: stone that has been through the fire already.
func _black(k: float) -> void:
	var e := Favour.ends_of(true)
	var u: Vector2 = (e[1] - e[0]).normalized()
	var half: float = e[0].distance_to(e[1]) / FavourData.PARTS / 2
	for i in FavourData.PARTS:
		var kk := clampf(k * FavourData.PARTS - i, 0, 1)
		if kk > .02: _piece(Favour.part(i, true), u, half, kk, "black", i)


# ---------------------------------------------------------------- what is carried, and what carries it

static func load_of(ci: CanvasItem, kind: String, p: Vector2, size: float, turn: float) -> void:
	if kind == "bale":
		AshArt.put(ci, "bale", p, turn + PI / 2, size)
	else: _stone(ci, p, 15 * size, 4.0 if kind == "stone" else 9.0, Color("#948a7c") if kind == "stone" else Color("#3b3638"))


func _sledge(p: Vector2, turn: float, load: int) -> void:
	AshArt.put(self, "sled-loaded" if load > 0 else "sled-empty", p, turn + PI / 2, 1.15, Color.WHITE, 6)


func _cart(p: Vector2, bales: int) -> void:
	AshArt.put(self, "haycart", p, 0, 1, Color.WHITE, 8)
	if bales <= 0:      # (all of it handed on: its boards)
		draw_rect(Rect2(p - Vector2(27, 45), Vector2(54, 88)), Color("#5e4328"))
		for i in 5: draw_rect(Rect2(p + Vector2(-26 + i * 10.6, -44), Vector2(9.4, 86)), Color("#8d6a42") if i % 2 else Color("#7d5c38"))


func _hay(p: Vector2, n: int) -> void:
	for i in mini(n, 8): load_of(self, "bale", p + Vector2(-20 + 40 * (i % 2) + 3 * sin(i), 14 - 24 * int(i / 2.0)) , 1.0, PI / 2 + .06 * sin(i * 3))


# ---------------------------------------------------------------- the grass

func _patch(g: Dictionary) -> void:
	var p: Vector2 = g.p
	var sd := p.x * .01
	var r := FavourData.PATCH_R
	draw_colored_polygon(_oval(p, r * 1.08, r * .8, .07, sd), Color(.36, .50, .21, .38 * (1 - g.ash * .6)))
	for i in 46:
		var a := i * 2.4
		var q := p + Vector2(cos(a), sin(a) * .74) * r * sqrt((i + .5) / 46.0)
		var grey: bool = _r(i + sd) < g.ash
		var c := Color("#9a948c") if grey else Color("#6fae3c") if g.new > .4 else Color("#7f9c48")
		if g.burnt > .4: c = Color("#2e2826")
		for b in 3: draw_line(q, q + Vector2(-4 + 4 * b + 1.5 * sin(Run.time * 1.4 + i), -10 - 3 * _r(i * 3 + b)), c.darkened(.12 * b), 2.2, true)
	# (ash lies over it in a sheet that thins out)
	if g.ash > .05:
		for i in 5: draw_colored_polygon(_oval(p + Vector2(cos(i * 1.9 + sd), sin(i * 2.3 + sd) * .7) * r * .42, r * (.5 + .08 * i), r * (.34 + .05 * i), .09, sd + i), Color(.69, .67, .64, .17 * g.ash))
	if g.keeps > 0 and g.new <= .4: for i in 8: draw_circle(p + Vector2(cos(i * 2.1 + sd), sin(i * 1.7) * .7) * r * .7, 2.4, Color(.75, .93, 1, .6 * minf(1, g.keeps / 6)))


## What was coming up in Wenna's field, down to the stalk, with hoofs all over it.
func _eaten() -> void:
	var p := Favour.sq(FavourData.FIELD)
	for i in 60:
		var q := p + Vector2(_r(i) * 2 - 1, _r(i + 90) * 2 - 1) * Vector2(150, 88)
		if i % 3:
			for x in [-2.6, 2.6]: draw_colored_polygon(_oval(q + Vector2(x, 0), 2.1, 4.2), Color(.20, .15, .09, .5))
		else: draw_line(q, q + Vector2(1, -5), Color("#7a7a3c"), 2.4, true)


## The farm's dog: curled up; ears; on his feet.
func _dog(p: Vector2, d: Dictionary) -> void:
	var up: bool = Favour.w.ends >= 0 and Favour._d().caught
	var n := "dog-asleep" if not up and d.wake < .6 else "dog-barking" if up and fmod(Run.time, .8) < .5 else "dog-standing"
	AshArt.put(_up, n, p, 0, 1.35 + (.012 * sin(Run.time * 1.9) if n == "dog-asleep" else 0.0) + (.05 if d.ear > 0 else 0.0), Color.WHITE, 4)


# ---------------------------------------------------------------- the end of it

func _bread(p: Vector2) -> void: AshArt.put(self, "bread", p, 0, 1.7)


func _fire(p: Vector2) -> void:
	for i in 4:
		var a := i * PI / 4 + .3
		draw_line(p - Vector2.from_angle(a) * 20, p + Vector2.from_angle(a) * 20, INK, 9, true)
		draw_line(p - Vector2.from_angle(a) * 19, p + Vector2.from_angle(a) * 19, Color("#5b3d27"), 5.6, true)
	for i in 8:
		var h := fposmod(Run.time * 1.2 + i * .37, 1.0)
		draw_circle(p + Vector2(sin(i * 2.4 + Run.time) * 9 * (1 - h), -h * 20), 9 * (1 - h) + 2, Color(1, .82 - .5 * h, .28, .7 * (1 - h)))

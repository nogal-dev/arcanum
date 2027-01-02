class_name ArmourFX
## How the armours look (v0.224, docs/armaduras.md; what they do, Armours). What is solid comes drawn, in sheets of frames (tools/carto/armours.cjs); fire, wind, lightning, the serpent's body, the red-hot robe and your shadow are painted live.
## What you wear goes over your body and under your head (Wear, a part of your own drawing); ground: under the creatures; top: over them; over: over your head too.

const SQ := 48.0
const U := 100 / 1.1       # a square of the Cartographer's drawing, on a human mage
## Each sheet: how many squares wide its frames are (eight a row).
const SHEETS := {"serpent": 1.0, "rocks": 1.7, "ram": 1.7, "rocks_on": 3.4, "plate": .75, "suit": 1.9, "suit_on": 2.2, "bark": 1.3, "antlers": 1.9, "bush": 1.15, "mantle": 1.5, "rime": 4.3, "spike": .5, "half": 1.4, "paw": 2.5, "claw": 4.4, "horn": 1.1,
	"jet": 2.6, "blow": 4.2, "wings": 3.0, "feather": .7, "hands": 1.7}
const SHORT := {"rime": 1, "spike": 4, "feather": 1}
const OF := {"fire": [], "water": ["serpent"], "earth": ["rocks", "ram", "rocks_on"], "wind": [], "lightning": [], "steel": ["plate", "suit", "suit_on"], "plant": ["bark", "antlers", "bush"], "frost": ["mantle", "rime", "spike"],
	"sand": ["half", "paw", "claw", "horn"], "steam": ["jet", "blow"], "light": ["wings", "feather"], "dark": ["hands"]}
const DONE := {"fire": "#ffbe5a", "water": "#96d2ff", "earth": "#ebcd96", "wind": "#e1f0f5", "lightning": "#ffeb82", "steel": "#ffe18c", "plant": "#d7fa8c", "frost": "#d2f0ff", "sand": "#f5dca0", "steam": "#ffaa6e", "light": "#fff4be", "dark": "#b78bff"}
const VIOLET := Color("#7c4fd0")
## The lights and darks of your picture, turned into other colours.
const HOT := ["#1d0705", "#47110b", "#74190d", "#9c2611", "#bd3716"]
const VOLT := ["#17100a", "#8a5a1c", "#f2c64a", "#fffdf0"]
const GLOOM := ["#0b0712", "#150b28", "#2f1a55", "#54319c"]
## The four plates: which, where it goes on you and the order they are laid in.
const PLATES := [[3, .1, 0.0], [2, -.2, 0.0], [0, -.045, -.245], [1, -.045, .245]]
static var _pics := {}
static var _asked := {}


static func ready(el: String) -> void:
	for n in OF.get(el, []):
		if _pics.has(n) or _asked.has(n): continue
		_asked[n] = 1
		ResourceLoader.load_threaded_request("res://assets/spells/armours/%s.webp" % n)


static func _tex(n: String) -> Texture2D:
	if not _pics.has(n):
		var f := "res://assets/spells/armours/%s.webp" % n
		_pics[n] = ResourceLoader.load_threaded_get(f) if _asked.has(n) else load(f)
	return _pics[n]


static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0, 1, clampf(x, 0, 1))
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)


## A frame, `k` times as big as it is drawn on a human.
static func pic(fx: OrbFX, n: String, i: int, p: Vector2, a := 0.0, k := 1.0, al := 1.0, tint := Color.WHITE) -> void:
	if al <= .01 or k <= .01: return
	fx._flush()
	var tex := _tex(n)
	var c := tex.get_width() / float(SHORT.get(n, 8))
	fx.draw_set_transform(p, a, Vector2.ONE * k * SHEETS[n] * U / c)
	fx.draw_texture_rect_region(tex, Rect2(-c / 2, -c / 2, c, c), Rect2(i % 8 * c + .5, i / 8 * c + .5, c - 1, c - 1), Color(tint, al))
	fx.draw_set_transform_matrix(Transform2D.IDENTITY)


## One drawn from each of sixteen sides, `more` frames of each: the nearest, turned the little that is left.
static func side(fx: OrbFX, n: String, from: int, p: Vector2, a: float, k := 1.0, al := 1.0, more := 1, j := 0) -> void:
	var s := roundi(a / (TAU / 16))
	pic(fx, n, from + posmod(s, 16) * more + j, p, a - s * TAU / 16, k, al)


# ---------- where they are

## How much of it is on (0 to 1), and how complete it looks.
static func on(w: Dictionary) -> float: return eio(w.t / ArmourData.DRESS) * (1 - eio(w.off / ArmourData.UNDRESS) if w.off >= 0 else 1.0)
static func full(w: Dictionary) -> float: return 0.0 if w.full < 0 else eo((w.t - w.full) / .5) * (1 - seg(w.off, 0, .3) if w.off >= 0 else 1.0)
## The middle of whoever wears it, as drawn.
static func mid(w: Dictionary) -> Vector2: return Run.P.position + Run.P._look.position if w.of == null else w.c
static func size(w: Dictionary) -> float: return Player.SIZE.get(Save.d.get("race", "human"), 1.0) if w.of == null else 1.12
static func at(w: Dictionary, u: float, v: float) -> Vector2: return mid(w) + Vector2(u, v).rotated(w.face) * U * size(w)
static func _edge(w: Dictionary, own: Color) -> Color: return Effects.rim(w.el) if w.tier > 0 else own


# ---------- on you: a part of your own drawing, over your body and under your head

class Wear:
	var rags: Node2D
	var skin: Sprite2D
	var cape: Node2D
	var mane: Node2D
	var paint: Node2D
	var head: Sprite2D
	var lie: Node2D
	var shown := false

	static func _quad(half: float, arc: Dictionary) -> Node2D:
		var n := Node2D.new()
		var m := ShaderMaterial.new()
		m.shader = load("res://world/armour_fire.gdshader")
		n.material = m
		m.set_shader_parameter("half_", half)
		for k in arc: m.set_shader_parameter(k, arc[k])
		n.draw.connect(func(): n.draw_texture_rect(OrbFX.white(), Rect2(-half * U, -half * U, half * 2 * U, half * 2 * U), false))
		return n

	static func _own(shader: String) -> Sprite2D:
		var q := Sprite2D.new()
		q.centered = false
		q.offset = Vector2(-71, -72)
		q.material = ShaderMaterial.new()
		q.material.shader = load(shader)
		return q

	func _init(P: Player) -> void:
		rags = Node2D.new()
		skin = _own("res://world/armour_skin.gdshader")
		cape = _quad(1.05, {"n": 7.0, "sd": 3.0, "sp": 2.4, "r0": .05})
		mane = _quad(.62, {"n": 9.0, "sd": 60.0, "sp": 3.2, "r0": .08, "hw": 2.7})
		paint = Node2D.new()
		head = _own("res://world/armour_skin.gdshader")
		head.material.set_shader_parameter("head_only", true)
		head.material.set_shader_parameter("heads", load("res://assets/people/heads.png"))
		var i := P._sprite.get_index() + 1
		for n: Node2D in [rags, skin, cape, mane, paint, head]:
			P._look.add_child(n)
			P._look.move_child(n, i)
			i += 1
			n.hide()
		lie = Node2D.new()
		lie.material = ShaderMaterial.new()
		lie.material.shader = load("res://world/armour_flat.gdshader")
		lie.draw.connect(ArmourFX._lying.bind(lie))
		P._look.add_child(lie)
		P._look.move_child(lie, 0)


static var _wear: Wear
static var _whose: Player


## (Player._process)
static func dress(P: Player) -> void:
	var L := Run.ARMS.filter(func(w): return w.of == null and (w.off < 0 or w.off < ArmourData.UNDRESS))
	if L.is_empty() and (_whose != P or _wear == null or not _wear.shown): return
	if _whose != P or not is_instance_valid(_wear.paint):
		_wear = Wear.new(P)
		_whose = P
	var g := _wear
	var still: bool = P.hop.is_empty() and P.sits <= 0
	if L.is_empty():
		for n in [g.rags, g.skin, g.cape, g.mane, g.paint, g.head, g.lie]: n.hide()
		g.shown = false
		if still: P._look.scale = Vector2.ONE
		return
	g.shown = true
	var w: Dictionary = L[-1]
	w.face = P._look.rotation - PI / 2
	var k := on(w)
	var c := full(w)
	var air: Array = ["air", "arms"].map(func(n): return P._sprite.material.get_shader_parameter(n))
	g.head.show()
	g.head.texture = P._sprite.texture
	g.head.scale = P._sprite.scale
	g.head.material.set_shader_parameter("which", Vector2(maxi(0, ["human", "elf", "dwarf", "halfling", "orc"].find(Save.d.get("race", "human"))), 1 if Save.d.get("gender", "m") == "f" else 0))
	for q in [g.head, g.skin]: for i in 2: q.material.set_shader_parameter(["air", "arms"][i], air[i])
	for n: Node2D in [g.paint, g.rags]:
		n.show()
		n.global_transform = Transform2D.IDENTITY
	if still: P._look.scale = Vector2.ONE * (1 + (.08 * k if w.el == "wind" else 0.0))
	# the robe itself
	var ramp: Array = {"steam": HOT, "lightning": VOLT, "dark": GLOOM}.get(w.el, [])
	g.skin.visible = not ramp.is_empty()
	if g.skin.visible:
		var m: ShaderMaterial = g.skin.material
		g.skin.texture = P._sprite.texture
		m.set_shader_parameter("ramp", PackedVector3Array(ramp.map(func(h): var q := Color(h); return Vector3(q.r, q.g, q.b))))
		m.set_shader_parameter("many", ramp.size())
		m.set_shader_parameter("k", 1.0 if w.el == "dark" else k * (.95 if w.el == "steam" else .28))
		var rim := _edge(w, VIOLET)
		m.set_shader_parameter("edge", Color(rim, 1.0 if w.el == "dark" else 0.0))
		m.set_shader_parameter("up", _climbs(w) if w.el == "dark" else 1.0)
		m.set_shader_parameter("s", w.t)
		var z := lerpf(1, 1.18 + .3 * c, k) if w.el == "dark" else 1.0
		g.skin.scale = P._sprite.scale * z
		g.skin.position = Vector2(0, (.07 + .05 * c) * U * k) if w.el == "dark" else Vector2.ZERO
	# cape and mane
	for n: Node2D in [g.cape, g.mane]: n.visible = w.el == "fire"
	if w.el == "fire":
		var back := clampf(-P.velocity.rotated(-w.face).y / 200, -1, 1) * .35
		var sway := .25 * sin(w.t * 2.2) + back
		var run := clampf(P.velocity.rotated(-w.face).x / 200, -.3, 1)
		for q: Array in [[g.cape, {"R": .56 + .24 * c + .08 * run, "hw": 1.28 + .1 * c, "hot": -.55 + .35 * c, "sway": sway}], [g.mane, {"R": .33 + .1 * c, "hot": .9 + .3 * c, "sway": sway * .5}]]:
			q[0].rotation = -PI / 2
			q[0].scale = Vector2.ONE * size(w)
			for p in q[1]: q[0].material.set_shader_parameter(p, q[1][p])
			q[0].material.set_shader_parameter("k", maxf(k, .01))
			q[0].material.set_shader_parameter("s", fposmod(w.t, 600))
			q[0].modulate.a = minf(1, k * 4)
	# your shadow, before it climbs on you and after it comes down
	g.lie.visible = w.el == "dark" and _lies(w) > .01
	if g.lie.visible:
		g.lie.global_transform = Transform2D.IDENTITY
		g.lie.set_meta("w", w)
		g.lie.queue_redraw()
	if w.el == "dark": _rags(OrbFX.on(g.rags), w)
	for q in L: _paint(OrbFX.on(g.paint), q)


## What is painted over your body, for whoever wears it.
static func _paint(fx: OrbFX, w: Dictionary) -> void:
	match w.el:
		"earth": fx.lines(_rocks.bind(fx, w))
		"lightning": fx.lines(_hair.bind(fx, w))
		"steel": fx.lines(_plates.bind(fx, w))
		"plant": fx.lines(_bark.bind(fx, w))
		"frost": fx.lines(_mantle.bind(fx, w))
		"sand": fx.lines(_beast.bind(fx, w))
		"steam": fx.lines(_seams.bind(fx, w))
		"light": fx.lines(_wings.bind(fx, w, Vector2.ZERO, Color.WHITE))
		"dark": fx.lines(_hands.bind(fx, w))


# ---------- the layers of the world

static func ground(fx: OrbFX, t: float) -> void:
	for w in Run.ARMS: fx.lines(_ground.bind(fx, w, t))


static func _ground(fx: OrbFX, w: Dictionary, t: float) -> void:
	var live: bool = w.off < 0 or w.off < ArmourData.UNDRESS
	var k := on(w) if live else 0.0
	var c := full(w) if live else 0.0
	var o := mid(w)
	if w.el == "plant": _bushes(fx, w)
	if w.el == "frost": _trail(fx, w)
	if live:
		match w.el:
			"fire": RingFX.glow(fx, o, (1.15 + .5 * c) * U * 1.3 * k + 1, Color(1, .55, .2, .42 * k))
			"lightning": RingFX.glow(fx, o, (.8 + .35 * c) * U * k + 1, Color(1, .9, .43, .4 * k * (.8 + .2 * sin(t * 23))))
			"steam": RingFX.glow(fx, o, (.75 + .25 * c) * U, Color(1, .43, .2, .45 * k * (.8 + .2 * sin(t * 7))))
			"light":
				RingFX.glow(fx, o, (1.0 + .4 * c) * U * 1.25, Color(1, .93, .63, .46 * k))
				_wings(fx, w, Vector2(6, 9), Color.BLACK)
			"wind":
				fx.disc(o + Vector2(5, 15) * k, 15 * size(w), Color(.05, .04, .03, .3 * k))
				_skirt(fx, w)
			"plant": RingFX.glow(fx, o, .6 * U, Color(.75, .94, .47, .3 * k))
			"frost": if k > .02: pic(fx, "rime", 0, o, 0, ArmourData.KINDS.frost.near * Armours.wider(w) / (1.9 * U) * k, (1 - .45 * c) * k)
			"steel":
				var open := eo(w.t / .25) * (1 - eio(seg(w.t, .6, .9)))
				if w.s.plates < ArmourData.KINDS.steel.plates: open = maxf(open, .8 * seg(w.s.forged, ArmourData.KINDS.steel.forge - .35, ArmourData.KINDS.steel.forge - .1))
				if w.s.made > 0: open = maxf(open, .8 * (1 - eio(seg(w.t - w.s.made, .2, .5))))
				if w.off >= 0: open = 1 - eio(seg(w.off, .3, .6))
				if open > .02: TrapFX._circle(fx, o, .62 * U * size(w) * lerpf(.7, 1, open), open, t * 1.4, Color(1, .88, .55, open), Color(.55, .36, .1, .8 * open), 1.5)
		# on a companion it goes under them, and shows all round
		if w.of != null: _under(fx, w, t)
	if w.s.get("suit") != null and w.t - w.full < 99:
		var s: Dictionary = w.s.suit
		var open: float = eo(s.t / .3) * (1 - eio(seg(s.t, 1.0, 1.5)))
		if open > .02: TrapFX._circle(fx, s.p, .66 * U * open, open, t * 1.4, Color(1, .88, .55, open), Color(.55, .36, .1, .8 * open), 1.5)
	for f in w.fx: _fx_ground(fx, w, f)


static func _under(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var k := on(w)
	match w.el:
		"fire":
			for i in 11:
				var a: float = w.face + PI + (i - 5) * .34
				var l := (.5 + .2 * full(w)) * U * k * (.75 + .3 * sin(w.t * (7 + _rnd(i) * 4) + i * 2))
				ChannelFX._drop(fx, mid(w) + _dir(a) * (6 + l * .5), _dir(a + .12 * sin(w.t * 6 + i)), l * 1.5, 6.5, Color("#4a1408"), Color(["#ee6a20", "#ffab2b", "#ffd860"][i % 3]))
		_: _paint(fx, w)


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.ARMS: fx.lines(_top.bind(fx, w, t))


static func _top(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.s.get("suit") != null: _suit(fx, w, w.s.suit)
	if w.el == "fire" and w.off < 0 and w.full >= 0 and w.s.get("feeds", 0) > 0: _feeds(fx, w, t)
	for f in w.fx: _fx_top(fx, w, f, t)


static func over(fx: OrbFX, t: float) -> void:
	for w in Run.ARMS: if w.off < 0 or w.off < ArmourData.UNDRESS: fx.lines(_over.bind(fx, w, t))


static func _over(fx: OrbFX, w: Dictionary, t: float) -> void:
	var k := on(w)
	var c := full(w)
	match w.el:
		"water": _serpent(fx, w)
		"wind": _gale(fx, w, k, c)
		"plant":
			var z := size(w)
			if k < .999: pic(fx, "antlers", 32 + clampi(int(k * 8), 0, 7), mid(w), w.face, z)
			else:
				if c < 1: side(fx, "antlers", 0, mid(w), w.face, z)
				if c > 0: side(fx, "antlers", 16, mid(w), w.face, z * lerpf(.9, 1, c), minf(1, c * 2))
				OrbitFX._crosses(fx, mid(w), fposmod(w.t, 2.0) / .9)
		"sand": if k > .3 and w.of == null: side(fx, "horn", 0, mid(w), w.face, size(w) * seg(k, .3, 1) * (.8 + .2 * c))
		"light":
			if c > .02: for q: Array in [[.02, "#7a5410", 1.5], [.02, "#ffe08a", 0.0], [.008, "#ffffff", 0.0]]: fx.ring(at(w, -.01, 0), .2 * U * size(w) * lerpf(.6, 1, c), (q[0] * U * 2 + q[2] * 2) * c, Color(q[1]))
		"dark":
			if w.off < 0 and w.t - w.s.get("sip", -9.0) < .5:
				for i in 7:
					var u := fposmod(t * 1.5 + i / 7.0, 1.0)
					var p := mid(w) + _dir(i * 2.4 + int(t * 1.5 + i / 7.0) * 1.7) * 44 * (1 - eio(u))
					fx.disc(p, 3.6 * lens(.15 + .8 * u), Color("#0b0712"))
					fx.disc(p, 2.5 * lens(.15 + .8 * u), Color("#d8326a") if i % 2 else Color("#ff9ab8"))


# ---------- what has just happened

static func _fx_ground(fx: OrbFX, w: Dictionary, f: Dictionary) -> void:
	var x: float = f.t / f.life
	match f.k:
		"whole":
			RingFX.glow(fx, mid(w), (.5 + 1.1 * eo(x)) * SQ * 1.4, Color(Color(DONE[w.el]), .6 * (1 - x)))
			fx.ring(mid(w), (.45 + .75 * eo(x)) * SQ, 2.6 * (1 - x), Color(Color(DONE[w.el]), 1 - x))
		"plate":      # the plate that has stopped it: it jumps off, lies there and crumbles
			var q: Array = PLATES[f.n]
			var go := eo(f.t / .38)
			var p: Vector2 = f.p + Vector2(q[1], q[2]).rotated(w.face) * U + _dir(f.a + PI + (f.seed % 7 - 3) * .2) * 30 * go
			var gone := 1 - eio(seg(f.t, .62, .85))
			fx.disc(p + Vector2(3, 4 + 12 * lens(go)), 6.5 * gone, Color(.05, .04, .03, .28))
			pic(fx, "plate", q[0] * 16, p - Vector2(0, 7 * lens(go)), f.a + 2.6 * go, (1 + .2 * lens(go)) * gone)
			for i in 9: fx.disc(p + _dir(i * 2.4) * 9 * seg(f.t, .6, .9), 1.5 * lens(seg(f.t, .6, .9)), Color("#c3d2df") if i % 2 else Color("#8096ac"))
		"burst":
			for i in 3: fx.ring(f.p, f.R * eo(x * 1.3 - i * .12), (9 - 2.4 * i) * (1 - x), Color(Color(DONE[w.el]), (1 - x) * .9))
		"bolt":
			for i in 7:
				var p: Vector2 = f.p.lerp(f.to, (i + .5) / 7.0)
				fx.disc(p + _dir(i * 2.4) * 5, 7 * (1 - x), Color(.14, .1, .05, .4 * (1 - x)))


static func _fx_top(fx: OrbFX, w: Dictionary, f: Dictionary, t: float) -> void:
	var x: float = f.t / f.life
	var d := _dir(f.a)
	var who: Vector2 = f.who.position if f.has("who") and is_instance_valid(f.who) else f.get("last", f.p + d * 40)
	f.last = who
	match f.k:
		"lick":
			if f.t < .5: _tongue(fx, mid(w) + d * 7, who, f.t, eio(seg(f.t, .18, .46)), eo((f.t + .02) / .09), 6.6, 0.0)
		"stuck":
			var shut := 1 - seg(f.t, f.life - .25, f.life)
			for i in 15:
				var a: float = f.a + (i - 7) * .24
				var p: Vector2 = f.p + _dir(a) * (5 + 9 * _rnd(f.seed + i)) + Vector2(0, 7 * (1 - shut))
				fx.disc(p, (4.4 + 2.2 * _rnd(i * 3)) * shut + 1, Color("#5d4423"))
				fx.disc(p - Vector2(.8, 1), (4.0 + 2.2 * _rnd(i * 3)) * shut, Color(["#cfa968", "#e6ca8f", "#a57f45"][i % 3]))
		"jet": pic(fx, "blow", clampi(int(x * 10), 0, 9), f.p + d * 46, f.a, .55)
		"blast": pic(fx, "blow", clampi(int(x * 10), 0, 9), mid(w) + d * 40, f.a, .42, .9)
		"flash":
			RingFX.glow(fx, mid(w) + d * 14, 78, Color(1, .97, .84, .65 * (1 - x)))
			for i in 11:
				var b := _dir(f.a + (i - 5) * .27)
				LateFX._ray(fx, mid(w), b, 12 + 30 * eo(x), 24 + 46 * eo(x) * (1.0 if i % 2 else .75), 2.6 * (1 - x), Color("#ffe08a") if i % 2 else Color.WHITE, Color("#b17a22", .8 * (1 - x)))
		"hand":      # a hand of your shadow, to whoever struck
			var reach := lens(minf(1, x * 1.1))
			var to: Vector2 = f.p.lerp(who, reach)
			var bow := d.orthogonal() * 12
			for q: Array in [[1.5, VIOLET], [0.0, Color("#150b28")]]:
				var pts := range(12).map(func(i): return f.p.lerp(to, i / 11.0) + bow * lens(i / 11.0) * sin(f.t * 9))
				fx.ribbon(pts, range(12).map(func(i): return lerpf(6.5, 3.2, i / 11.0) + q[0]), q[1])
				for j in 4:
					var e := _dir(f.a + (j - 1.5) * .42 * (1.3 - reach * .6))
					fx.ribbon([to, to + e * 8, to + e * 14], [2.4 + q[0], 1.8 + q[0], .1], q[1])
		"gulp":
			for i in 11:
				var a: float = f.a + (_rnd(f.seed + i) - .5) * 3.4
				ChannelFX._drop(fx, f.p + _dir(a) * (4 + 24 * eo(x) * (.4 + .6 * _rnd(i * 3))), _dir(a), 7 * (1 - x), 2.3 * (1 - x), Color("#12305c"), Color("#8fccff") if i % 3 else Color("#eaf8ff"))
		"aside":
			for i in 3:
				var pts := []
				var ws := []
				for j in 11:
					var u := j / 10.0
					pts.append(f.p - d * 26 + d * 52 * u + d.orthogonal() * f.side * (-14 - 7 * i + 26 * u * u))
					ws.append((2.3 - .4 * i) * lens(u) * lens(seg(x * 1.5 - u * .5, 0, 1)))
				fx.ribbon(pts, ws.map(func(v): return v * 1.6 + .6 * minf(1, v)), Color("#6d929c", .8))
				fx.ribbon(pts, ws, Color("#ffffff") if i == 0 else Color("#dfe9ed"))
		"crash":
			for i in 10:
				var a: float = f.a + PI + (_rnd(f.seed + i) - .5) * 3.2
				var p: Vector2 = f.p + _dir(a) * 42 * eo(x) * (.35 + .7 * _rnd(i * 3))
				fx.disc(p, 7 * (1 - x) * (.5 + _rnd(i)), Color("#b5a88f", .55 * (1 - x)))
				if i % 2: TrapFX._rock(fx, p - Vector2(0, 12 * lens(x)), 5.5 * (1 - .5 * x), i + x * 5, 1 - eio(seg(x, .7, 1)))
			if x < .4: LateFX._star(fx, f.p, 30 * (1 - x / .4), f.a, Color("#fff6e0"))
		"bolt":
			var ink := OrbFX.inks("lightning")
			for j in 4:
				var q := 1 - seg(f.t, .05 + .07 * j, .24 + .07 * j)
				if q <= 0 or f.pic == null: continue
				fx._flush()
				fx.draw_set_transform(f.p.lerp(f.to, j / 4.0), f.face, Vector2(Player.hand_side(), 1) * Player.SPR)
				fx.draw_texture(f.pic, Vector2(-71, -72), Color(3, 2.3, .6, .7 * q))
				fx.draw_set_transform_matrix(Transform2D.IDENTITY)
			var n := int(f.t * 20)
			if x < .8:
				fx.bolt(f.p, f.to, 7.5 * (1 - x), f.seed + n * 7, ink, _edge(w, Color("#8a5a10")), false)
				for i in 5:
					var p: Vector2 = f.p.lerp(f.to, _rnd(f.seed + i + n))
					fx.bolt(p, p + _dir(_rnd(i + n * 3) * TAU) * 24, 2.4 * (1 - x), i * 31 + n, ink, _edge(w, Color("#8a5a10")))
		"claw":
			var i := _stage(f.t, [0, .05, .09, .13, .17, .2, .26, .33, .4, .47, .54, .6, .66, .71])
			pic(fx, "claw", i, mid(w), f.a, size(w) * Armours.wider(w))
			if f.t > .2:
				var y := seg(f.t, .2, .6)
				var p: Vector2 = mid(w) + d * 118 * Armours.wider(w)
				for j in 14: fx.disc(p + _dir(j * 2.4) * 30 * eo(y) * (.3 + .8 * _rnd(j)), (2 + 3.4 * _rnd(j * 3)) * (1 - y), Color(["#cfa968", "#e6ca8f", "#a57f45"][j % 3]))
		"feather":
			var fl: float = ArmourData.KINDS.light.flies
			if f.t < fl:
				var s := 1 if f.seed % 2 else -1
				var a0: Vector2 = mid(w) + Vector2(-.25, .55 * s).rotated(w.face) * U
				var m: Vector2 = a0.lerp(who, .45) + d.orthogonal() * s * 26
				var way := func(v: float) -> Vector2: return a0.lerp(m, v).lerp(m.lerp(who, v), v)
				var v: float = f.t / fl * (.4 + .6 * f.t / fl)
				var p: Vector2 = way.call(v)
				RingFX.glow(fx, p, 20, Color(1, .93, .63, .6))
				fx.ribbon(range(9).map(func(j): return way.call(maxf(0, v - .03 * j))), range(9).map(func(j): return 1.5 * (1 - j / 8.0)), Color("#ffe08a", .8))
				pic(fx, "feather", 0, p, (way.call(minf(1, v + .03)) - p).angle(), .75)
			else: LateFX._star(fx, who, 20 * (1 - (f.t - fl) / .25), f.a, Color("#fff6cf"))
		"whistle": for i in 4: LateFX._star(fx, mid(w) + _dir(i * TAU / 4 + .6) * (12 + 16 * eo(x)), 9 * (1 - x), i, Color.WHITE)
		"falls": pic(fx, "suit_on", 11 - clampi(int(x * 12), 0, 11), f.p, f.a - PI / 2, 1.0, 1 - seg(x, .8, 1))
		"burst": RingFX.glow(fx, f.p, f.R * 1.1, Color(Color(DONE[w.el]), .6 * (1 - x) * (1 - x)))


static func _stage(s: float, at_: Array) -> int:
	var i := 0
	while i < at_.size() - 1 and s >= at_[i + 1]: i += 1
	return i


# ---------- fire

## A tongue of flame from a to b, from u0 to u1 of the way; `blue`: how much of its end is mana.
static func _tongue(fx: OrbFX, a: Vector2, b: Vector2, s: float, u0: float, u1: float, w: float, blue: float) -> void:
	if u1 - u0 < .05: return
	var v := (b - a)
	var o := v.normalized().orthogonal()
	var P := range(22).map(func(i): return lerpf(u0, u1, i / 21.0))
	var pts := P.map(func(u): return a + v * u + o * (9 * lens(u) + 3.2 * lens(u) * sin(u * 10 - s * 9)))
	var wide := range(22).map(func(i):
		var q: float = i / 21.0
		return w * (1 - .62 * q) * (.75 + .3 * sin(P[i] * 13 - s * 15)) * minf(1, q * 7 + .15) * minf(1, (1 - q) * 5 + .06))
	fx.ribbon(pts, wide.map(func(x): return x + 1.5 * minf(1, x)), Color("#4a1408"))
	for z: Array in [["#c2330f", 1.0], ["#f07a1c", .74], ["#ffc23a", .46], ["#fff2b8", .2]]: fx.ribbon(pts, wide.map(func(x): return x * z[1]), Color(z[0]))
	if blue <= 0: return
	for z: Array in [["#2f78d8", 1.0, .5], ["#6fb4ff", .7, .6], ["#d8f0ff", .35, .7]]:
		fx.ribbon(pts, range(22).map(func(i): return wide[i] * z[1] * seg(P[i], z[2], z[2] + .2)), Color(z[0]))


## What burns near you feeds you: threads of flame that reach you as mana.
static func _feeds(fx: OrbFX, w: Dictionary, t: float) -> void:
	var d := ArmourData.KINDS.fire
	var n := 0
	for e in Armours._near(w, w.c, d.near * Armours.wider(w)):
		if e.st.fire <= 0 or n >= d.most: continue
		n += 1
		_tongue(fx, e.position, mid(w), t + n * .7, .12, .94, 3.3, 1.0)


# ---------- water: the serpent

## Where its way goes at q (in squares), j of the way back from its head.
static func _way(w: Dictionary, q: float, j: float, z: Dictionary) -> Vector2:
	var o := mid(w)
	var R := (.37 + .085 * j) * U
	if z.is_empty(): return o + _dir(w.s.phi + q * U / (.37 * U)) * R
	var th: float = z.th
	var qe: float = z.D / U
	var qr: float = qe + .42 * z.turns
	var re: float = z.r - 3.5 * eio(seg(z.u, .5, .8)) + 1.6 * sin(z.u * 20) * seg(z.u, .5, .7)
	if q < 0: return o + _dir(th + q / .37) * R
	if q < qe:
		var u := q / qe
		return (o + _dir(th) * R).lerp(z.e + _dir(th) * re, u) + _dir(z.dir).orthogonal() * 6 * lens(u) * sin(u * 8 - z.u * 9)
	if q < qr: return z.e + _dir(th + (q - qe) / .42) * re
	if q < qr + qe:
		var u := (q - qr) / qe
		return (z.e + _dir(th + z.turns) * re).lerp(o + _dir(th + PI) * R, u)
	return o + _dir(th + PI + (q - qr - qe) / .37) * R


const TAKES := 1.95
static func _serpent(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	if k < .05: return
	var c := full(w)
	var s: float = w.t
	var z := {}
	w.s.get_or_add("phi", w.face)
	var head: float = 0.0
	var co = w.s.get("coil")
	var dt: float = s - w.s.get("seen", s)
	w.s.seen = s
	var long: float = (2.2 + .75 * c) * k
	if co != null and s - co.at < TAKES and w.off < 0:
		if is_instance_valid(co.who) and co.who.hp > 0: co.p = co.who.position
		var v: Vector2 = co.p - mid(w)
		if not co.has("lead"):
			co.dir = v.angle()
			co.lead = fposmod(co.dir - PI / 2 - w.s.phi, TAU) * .37
		z = {"u": s - co.at, "e": co.p, "dir": v.angle(), "th": v.angle() - PI / 2, "D": v.length(), "r": clampf(co.r + 5, 15, 46), "turns": TAU * 1.5}
		var qe: float = z.D / U
		var qr: float = qe + .42 * z.turns
		head = lerpf(-co.lead, qe, eio(seg(z.u, 0, .33))) if z.u < .33 else lerpf(qe, qr - .35, eo(seg(z.u, .33, .72))) + .3 * seg(z.u, .72, 1.33) if z.u < 1.33 else lerpf(qr - .05, qr + qe + long, eio(seg(z.u, 1.33, TAKES)))
		w.s.phi = z.th + PI + long / .37      # (where it will be once it is back)
	else: w.s.phi += dt * (1.6 + .5 * c) * Armours.haste(w)
	# what it has just swallowed: it darts at it, and it goes down its body
	var gul: float = s - w.s.get("gulp", -9.0)
	var lunge := eo(gul / .06) * (1 - eio(seg(gul, .1, .44))) if gul < .5 and z.is_empty() else 0.0
	const N := 32
	var P := []
	var W := []
	for i in N + 1:
		var j := i / float(N)
		P.append(_way(w, head - long * j, j, z) + Vector2(sin(s * 5 + i * .9), cos(s * 5 + i * .9)) * .6)
		var r := (.064 + .027 * c) * (.9 if j < .06 else 1.0) * pow(1 - j, .42) * minf(1, .4 + k)
		if gul < 1.1: r *= 1 + .75 * exp(-pow((j - .06 - gul / 1.1 * .8) * 13, 2)) * (1 - gul * .5)
		W.append(maxf(r, .012) * U)
	if lunge > 0:
		var to: Vector2 = mid(w) + _dir(w.s.gulp_a) * .8 * U
		var A: Vector2 = P[20]
		var c1: Vector2 = A + P[21].direction_to(A) * .42 * U
		var c2: Vector2 = to - _dir(w.s.gulp_a) * .36 * U
		for i in 20: P[i] = P[i].lerp(A.bezier_interpolate(c1, c2, to, 1 - i / 20.0), lunge)
	fx.ribbon(P.map(func(p): return p + Vector2(4, 7)), W.map(func(x): return x * .95), Color(.05, .04, .03, .2))
	var ink := _edge(w, Color("#12305c"))
	if c > .05:      # fins all along it, whole
		for i in range(4, N - 7, 4):
			var b: Vector2 = P[i + 1].direction_to(P[i - 1])
			for S: float in [-1, 1]:
				var out := b.rotated(S * 2.15)
				if z.is_empty() and out.dot(P[i] - mid(w)) < 0: continue
				var l: float = (.13 - .0022 * i) * U * c * (1 + .2 * sin(s * 6 - i * .6))
				fx.ribbon([P[i], P[i] + out * (W[i] + l * .5), P[i] + out * (W[i] + l + 1.2)], [W[i] * .7 + 1.4, W[i] * .4 + 1.3, .2], ink)
				fx.ribbon([P[i], P[i] + out * (W[i] + l * .5), P[i] + out * (W[i] + l)], [W[i] * .7, W[i] * .4, .1], Color("#c9e9ff"))
	fx.ribbon(P, W.map(func(x): return x + 1.5), ink)
	fx.ribbon(P, W, Color("#1f57ac"))
	fx.ribbon(range(N + 1).map(func(i): return P[i] + Vector2(-.14, -.2) * W[i]), W.map(func(x): return x * .78), Color("#3f96ea"))
	fx.ribbon(range(N + 1).map(func(i): return P[i] + Vector2(-.26, -.36) * W[i]), W.map(func(x): return x * .44), Color("#8fccff"))
	for n in 9:      # foam that runs down its back
		var i := 2 + int(fposmod(n / 9.0 + s * .3, 1.0) * (N - 9))
		var q := range(4).map(func(j): return P[i + j] + P[i + j].direction_to(P[i + j + 1]).orthogonal() * W[i + j] * .42 * (1 if n % 2 else -1))
		fx.ribbon(q, [.1, .8, .7, .1], Color("#eaf8ff"))
	side(fx, "serpent", 16 if lunge > .2 or not z.is_empty() and z.u < .4 else 0, P[0], P[2].direction_to(P[0]).angle() + .1 * sin(s * 2.3), (1 + .22 * c) * minf(1, k * 1.3))


# ---------- earth

static func _rocks(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	var c := full(w)
	var z := size(w)
	var p := mid(w)
	if w.off >= 0: return pic(fx, "rocks_on", 10 + clampi(int(w.off / ArmourData.UNDRESS * 10), 0, 9), p, w.face, z * (1 + .1 * c))
	if k < .999: return pic(fx, "rocks_on", clampi(int(w.t / ArmourData.DRESS * 10), 0, 9), p, w.face, z)
	if w.s.has("charge"): return side(fx, "ram", 0, p, w.s.charge.dir.angle(), z)
	var going: bool = Run.P.velocity.length() > 20 if w.of == null else w.of.going.length() > 20
	var j := int(w.t / .13) % 4 if going else 0
	side(fx, "rocks", 64 if c > .3 else 0, p, w.face, z * (lerpf(.9, 1, c) if c > .3 else 1.0), 1, 4, j)


# ---------- wind

static func _skirt(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	if k < .05: return
	var s: float = w.t
	var v := clampf(Run.P.velocity.length() / 260, 0, 1) if w.of == null else 0.3
	var l := (.3 + .08 * full(w) + .24 * v) * k
	var hem := func(x: float) -> Vector2:
		var e := sqrt(maxf(0, 1 - x * x))
		return Vector2(-.1 - e * .1 - l * (.55 + .45 * e) * (1 + .24 * sin(x * 5.3 + s * 4) + .16 * sin(x * 9.5 - s * 6 + 1)), x * (.27 - .07 * v) + .05 * sin(s * 4 + x * 2) * (.4 + v))
	var H := range(19).map(func(i): return hem.call(i / 9.0 - 1))
	for q: Array in [[1.06, Color("#6d929c", .75)], [1.0, Color("#dfe9ed", .78)]]:
		var pts := PackedVector2Array()
		for h: Vector2 in H + [Vector2(-.02, .24), Vector2(-.06, 0), Vector2(-.02, -.24)]: pts.append(at(w, h.x * q[0], h.y * q[0]))
		ChannelFX._poly(fx, pts, q[1])
	for f: Array in [[-.6, 2.4, "#ffffff"], [-.22, 2.0, "#b9cbd3"], [.12, 3.4, "#ffffff"], [.58, 2.0, "#b9cbd3"]]:
		var h: Vector2 = hem.call(f[0])
		fx.ribbon(range(8).map(func(i): return at(w, lerpf(-.1, h.x + .02, i / 7.0), lerpf(f[0] * .22, h.y, i / 7.0) + .015 * sin(i - s * 6 + f[0] * 4))), range(8).map(func(i): return f[1] * lens(.05 + .12 * i) * k), Color(f[2], .9))


static func _gale(fx: OrbFX, w: Dictionary, k: float, c: float) -> void:
	var o := mid(w)
	var s: float = w.t
	var z := size(w) * U
	# as it comes and goes, streams that turn round you
	var turn := lens(w.t / .9) if w.off < 0 else lens(w.off / ArmourData.UNDRESS)
	if w.t < .9 or w.off >= 0:
		for i in 7:
			var a := i * TAU / 7 + s * 5
			var r := (.45 + .3 * _rnd(i)) * z * (1.25 - .4 * turn)
			_stream(fx, range(11).map(func(j): return o + _dir(a + j * .13) * r * (1 + .012 * j)), 1.9 * turn, .9)
	if c <= .02: return
	for i in 3:
		var a := s * 3.1 + i * TAU / 3 + .3 * sin(s * .9 + i)
		var l := (1.75 + .35 * sin(s * 1.3 + i * 2)) * c
		for q: Array in [[0.0, 1.9 - .35 * i], [-.08, .8], [.09, .7]]:
			_stream(fx, range(17).map(func(j): return o + _dir(a - j / 16.0 * l + (.25 if q[0] != 0 else 0.0)) * (.6 + .2 * j / 16.0 + .05 * i + q[0]) * z), q[1] * c * k, .85)


static func _stream(fx: OrbFX, pts: Array, w: float, al: float) -> void:
	var n := pts.size()
	var ws := range(n).map(func(i): return w * lens(.04 + .92 * i / (n - 1)))
	fx.ribbon(pts, ws.map(func(x): return x + .7 * minf(1, x)), Color("#6d929c", al * .7))
	fx.ribbon(pts, ws, Color("#dfe9ed", al))
	fx.ribbon(pts, ws.map(func(x): return x * .45), Color(1, 1, 1, al))


# ---------- lightning

static func _hair(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	var c := full(w)
	if k < .05: return
	var s: float = w.t
	var n := int(s * 14)
	var ink := OrbFX.inks("lightning")
	var edge := _edge(w, Color("#5a3606"))
	var z := size(w)
	for pass_ in 2:
		for i in 13:
			var x := i / 12.0 * 2 - 1
			var b0 := PI + x * 2.1 + .22 * (_rnd(i * 5) - .5)
			var l := (.18 + .11 * c) * k * (.5 + .85 * _rnd(i * 3 + 7) + .14 * _rnd(i + n)) * (1 - .3 * absf(x))
			var bn := .1 * (_rnd(i + n * 3) - .5)
			var pts := [[0.0, 0.0], [.38, .022 + bn * .1], [.46, -.02], [.74, .016], [1.0, bn * .35]].map(func(q):
				var b: float = b0 - x * .55 * q[0]
				return at(w, cos(b) * (.085 + l * q[0]) - sin(b) * q[1], sin(b) * (.085 + l * q[0]) + cos(b) * q[1]))
			var ws := [1.0, .62, .54, .26, .02].map(func(u): return .058 * U * z * (1 - .3 * absf(x)) * u)
			if pass_ == 0: fx.ribbon(pts, ws.map(func(u): return u + 1.3), edge)
			else:
				fx.ribbon(pts, ws, Color("#e8a21c") if i % 2 else Color("#ffe14a"))
				fx.ribbon(pts, ws.map(func(u): return u * .45), Color("#fffbd6"))
	for i in 4 + roundi(3 * c):
		var sd := int(s * 9 + i * .37) * 7 + i * 13
		if _rnd(sd) > .72: continue
		var b := PI + (_rnd(sd + 1) * 2 - 1) * 1.9
		var to := at(w, cos(b) * (.42 + .2 * c), sin(b) * (.46 + .2 * c)) if i % 2 else at(w, cos(b + .8) * .24, sin(b + .8) * .27)
		fx.bolt(at(w, cos(b) * .17, sin(b) * .2), to, 1.5 * k, sd, ink, edge, true, false)


# ---------- steel

static func _plates(fx: OrbFX, w: Dictionary) -> void:
	var z := size(w)
	for i in PLATES.size():
		var q: Array = PLATES[i]
		var born: float = eio(seg(w.t, .08 + .1 * i, .38 + .1 * i))
		if i >= w.s.plates: continue
		if i == w.s.plates - 1 and w.s.get("made", 0.0) > 0: born = minf(born, eio((w.t - w.s.made) / .35))
		if w.off >= 0: born *= 1 - eio(seg(w.off, .08 * i, .3 + .08 * i))
		if born < .05: continue
		var out := 1 + .9 * (1 - born)
		var at_ := at(w, q[1] * out, q[2] * out) + Vector2(-6 * (1 - born), 0)
		side(fx, "plate", q[0] * 16, at_, w.face, z * (1 + .25 * (1 - born)), minf(1, born * 3))
		var gl := lens(seg(w.t, .4 + .1 * i, .75 + .1 * i))
		if i == w.s.plates - 1 and w.s.get("made", 0.0) > 0: gl = maxf(gl, lens(seg(w.t - w.s.made, .25, .6)))
		if gl > .03: LateFX._star(fx, at_ - Vector2(2, 3), 8 * gl, .4, Color.WHITE)
	var g := on(w)
	if g > .1:      # the collar that holds them
		for q: Array in [[.165, .075, "#16202b"], [.165, .05, "#8096ac"], [.158, .016, "#d3dee8"], [.18, .012, "#f1bf4b"]]: fx.ring(at(w, -.01, 0), q[0] * U * z * g, q[1] * U * z * g, Color(q[2]))


static func _suit(fx: OrbFX, w: Dictionary, s: Dictionary) -> void:
	var gone := 1 - eio(seg(w.off, .1, .6)) if w.off >= 0 else 1.0
	if not s.up: return pic(fx, "suit_on", clampi(int(s.t / ArmourData.KINDS.steel.rise * 12), 0, 11), s.p, s.look - PI / 2)
	if gone < .97: return pic(fx, "suit_on", clampi(int(gone * 12), 0, 11), s.p, s.look - PI / 2, 1.0, minf(1, gone * 3))
	var e: float = w.t - s.punch
	var pose := 0
	if e < .3: pose = (1 if e < .06 or e > .18 else 2) + (0 if s.hand > 0 else 2)
	var p: Vector2 = s.p + _dir(s.look) * 5 * lens(e / .28)
	if w.t - s.hit < .18: p += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 1.6
	side(fx, "suit", pose * 16, p, s.look)


# ---------- plant

static func _bark(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	var c := full(w)
	var z := size(w)
	if k < .999: return pic(fx, "bark", 32 + clampi(int(k * 8), 0, 7), mid(w), w.face, z)
	side(fx, "bark", 16 if c > .5 else 0, mid(w), w.face, z)


static func _bushes(fx: OrbFX, w: Dictionary) -> void:
	var d := ArmourData.KINDS.plant
	var wide := Armours.wider(w)
	for i in w.s.path.size():
		var q: Dictionary = w.s.path[i]
		var left: float = d.stays - q.t
		var j := clampi(int(q.t / .1), 0, 4) if left > .45 else 5 + clampi(int((.45 - left) / .15), 0, 2)
		pic(fx, "bush", q.seed % 6 * 8 + j, q.p + _dir(q.seed) * 3, 0, .92 * wide)


# ---------- frost

static func _mantle(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	var c := full(w)
	var z := size(w)
	if k < .999: return pic(fx, "mantle", 32 + clampi(int(k * 8), 0, 7), mid(w), w.face, z)
	side(fx, "mantle", 16 if c > .3 else 0, mid(w), w.face, z * (lerpf(.9, 1, c) if c > .3 else 1.0))
	var u := fposmod(w.t * .8, 1.0)
	if u < .3: LateFX._star(fx, at(w, cos(int(w.t * .8) * 2.4) * .24, sin(int(w.t * .8) * 2.4) * .24), 7 * lens(u / .3), .4, Color.WHITE)


## The ice you leave: it goes from its oldest end.
static func _trail(fx: OrbFX, w: Dictionary) -> void:
	var L: Array = w.s.path
	if L.size() < 2: return
	var d := ArmourData.KINDS.frost
	var W := L.map(func(q): return d.wide * .62 * (.85 + .3 * _rnd(q.seed)) * minf(1, .35 + q.t * 4) * (1 - eio(seg(q.t, d.stays - .5, d.stays))))
	W[0] *= .3
	W[1] *= .8
	if w.off >= 0: W[-1] *= .3
	var pts := L.map(func(q): return q.p)
	for i in range(1, L.size() - 1):
		if W[i] < 6: continue
		var o: Vector2 = pts[i - 1].direction_to(pts[i + 1]).orthogonal() * (1 if L[i].seed % 2 else -1)
		pic(fx, "spike", L[i].seed % 4, pts[i] + o * W[i] * 1.05, o.angle() + (_rnd(L[i].seed) - .5) * .7, 1.1)
	for q: Array in [[1.4, 1.0, "#5a9cd0"], [0.0, 1.0, "#8fcdf2"], [0.0, .84, "#cfeeff"]]: fx.ribbon(pts, W.map(func(x): return x * q[1] + q[0]), Color(q[2], .93))
	for i in range(1, L.size() - 1, 2):      # clearer patches, and the scratches of your feet
		var v: Vector2 = pts[i - 1].direction_to(pts[i + 1])
		fx.ribbon([pts[i] - v.rotated(.7) * W[i] * .6, pts[i], pts[i] + v.rotated(.7) * W[i] * .6], [.1, W[i] * .16, .1], Color("#eefaff"))
		fx.ribbon([pts[i - 1] + v.orthogonal() * 4, pts[i] + v.orthogonal() * 5, pts[i + 1] - v.orthogonal() * 3], [.1, .55, .1], Color("#7db9e0"))


# ---------- sand

static func _beast(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	var c := full(w)
	var z := size(w)
	var p := mid(w)
	var j: int = [0, 1, 2, 3, 2, 1][int(w.t / .14) % 6]
	var out: bool = w.fx.any(func(f): return f.k == "claw")
	if k < .999:
		pic(fx, "half", 64 + clampi(int(k * 8), 0, 7), p, w.face, z)
		if not out: pic(fx, "paw", 64 + clampi(int(k * 8), 0, 7), p, w.face, z)
	else:
		side(fx, "half", 0, p, w.face, z * lerpf(.92, 1, c), 1, 4, j)
		if not out: side(fx, "paw", 0, p, w.face, z * lerpf(.78, 1, c), 1, 4, j)
	for i in 6:      # grains that fall off it
		var u := fposmod(w.t * 1.3 + _rnd(i), 1.0)
		fx.disc(at(w, -.25 + .5 * _rnd(i * 3), .2 + .3 * _rnd(i * 7)) + Vector2(2, 9) * u, 1.5 * (1 - u) * k, Color("#cfa968"))


# ---------- steam

static func _seams(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w)
	var c := full(w)
	var s: float = w.t
	var z := size(w)
	var p := .5 + .5 * sin(s * 7)
	var L := [range(13).map(func(i): return Vector2(-.05 + cos(PI + (i / 6.0 - 1) * 1.35) * .17, sin(PI + (i / 6.0 - 1) * 1.35) * .215)), [Vector2(-.13, .01), Vector2(-.17, -.012), Vector2(-.22, .012), Vector2(-.25, 0)],
		[Vector2(-.1, .11), Vector2(-.13, .15), Vector2(-.17, .16), Vector2(-.195, .19)], [Vector2(-.1, -.11), Vector2(-.13, -.15), Vector2(-.17, -.16), Vector2(-.195, -.19)]]
	if w.of == null:
		for q: Array in [[.02, "#f0581e", .55], [.01, "#ffb340", .95], [.004, "#fff3c4", 1.0]]:
			for l: Array in L: fx.ribbon(l.map(func(v): return at(w, v.x, v.y)), range(l.size()).map(func(i): return q[0] * U * z * (1 + .5 * c) * (.8 + .3 * sin(i - s * 8))), Color(Color(q[1]), q[2] * k * (.75 + .25 * p)))
	# thin jets at the seams; when it whistles, at all of them and long
	var j := int(s / .3846 * 12) % 12
	var wh: float = eio((s - w.s.get("since", 0.0)) / .3) if w.s.get("ready", false) else 0.0
	for q: Array in [[2.25, .22, .5], [-2.7, .18, .4]]: pic(fx, "jet", (j + int(q[0] * 3)) % 12 if q[0] > 0 else (j + 5) % 12, at(w, cos(q[0]) * .2, sin(q[0]) * .2) + _dir(w.face + q[0]) * U * q[1], w.face + q[0], q[1], .9 * k)
	if wh > .02:
		for q: Array in [[1.85, .42], [-2.05, .37], [2.95, .26]]: pic(fx, "jet", (j + int(q[1] * 10)) % 12, at(w, cos(q[0]) * .22, sin(q[0]) * .22) + _dir(w.face + q[0]) * U * q[1] * wh, w.face + q[0] + .06 * sin(s * 9), q[1] * wh * (1 + .08 * sin(s * 31)), .95)
	var puff: float = w.t / .7 if w.off < 0 else w.off / ArmourData.UNDRESS
	if puff < 1: for i in 4: pic(fx, "blow", clampi(int(puff * 10), 0, 9), mid(w) + _dir(i * TAU / 4) * 20, i * TAU / 4, .26, .9)


# ---------- light

static func _wings(fx: OrbFX, w: Dictionary, off: Vector2, tint: Color) -> void:
	var k := on(w)
	var c := full(w)
	var z := size(w)
	var al := 1.0 if tint == Color.WHITE else .2 * k
	if k < .999: return pic(fx, "wings", 32 + clampi(int(k * 8), 0, 7), mid(w) + off, w.face, z, al, tint)
	pic(fx, "wings", int(w.t / 1.848 * 16) % 16 + (16 if c > .15 else 0), mid(w) + off, w.face, z * (lerpf(.84, 1, c) if c > .15 else 1.0), al, tint)


# ---------- dark: your own shadow, which climbs on you

## How much of it has climbed, and how much lies on the ground. (As it goes, it comes down, draws in under your feet and is your shadow again.)
static func _climbs(w: Dictionary) -> float: return eio(seg(w.t, .22, .62)) * (1 - eio(seg(w.off, 0, .32)) if w.off >= 0 else 1.0)
static func _lies(w: Dictionary) -> float: return lens(seg(w.off, .02, .6)) if w.off >= 0 else eo(seg(w.t, 0, .2)) * (1 - eio(seg(w.t, .25, .6)))


static func _lying(n: Node2D) -> void:
	var w = n.get_meta("w")
	var P := Run.P
	if w == null or P == null: return
	var z := _lies(w)
	var tex := P._sprite.texture
	var way := Vector2.from_angle(.64) * 32 * z * size(w)
	for q: Array in [[1.07, VIOLET], [1.0, Color("#170d2c")]]:
		for j in 28:
			var u := j / 27.0
			n.draw_set_transform(mid(w) + Vector2(2, 4) + way * u, w.face + PI / 2, P._sprite.scale * (.62 + (.18 + .3 * z) * u) * (q[0] + .04 * (1 - u) * (q[0] - 1) * 10))
			n.draw_texture(tex, Vector2(-71, -72), q[1])


## Long rags that trail from its hem.
static func _rags(fx: OrbFX, w: Dictionary) -> void: fx.lines(func():
	var k := on(w) * _climbs(w)
	if k < .05: return
	var c := full(w)
	var s: float = w.t
	var z := lerpf(1, 1.18 + .3 * c, k)
	for pass_ in 2:
		for i in 7:
			var x := i / 3.0 - 1
			var b := PI + x * 1.1 + .25 * (_rnd(i * 7) - .5) + .05 * sin(s * 1.4 + i * 2)
			var l := (.2 + .45 * _rnd(i * 3 + 1)) * (.8 + .45 * c) * k * (1 + .12 * sin(s * 1.9 + i * 2.3))
			var pts := range(10).map(func(j):
				var u: float = j / 9.0
				var o := (.06 * sin(u * 4.5 - s * 3.2 + i * 1.9) + .16 * x * u) * u
				return at(w, -.07 - .05 * c + cos(b) * (.1 * z + l * u) - sin(b) * o, sin(b) * (.2 * z + l * u) + cos(b) * o))
			var ws := range(10).map(func(j): return (.05 + .05 * _rnd(i * 5)) * U * z * k * pow(1 - j / 9.0, .8) + .1)
			fx.ribbon(pts, ws.map(func(v): return v + 1.3) if pass_ == 0 else ws, _edge(w, VIOLET) if pass_ == 0 else Color(["#2a1746", "#3a2170", "#1d1038"][i % 3])))


static func _hands(fx: OrbFX, w: Dictionary) -> void:
	var k := on(w) * _climbs(w)
	if k < .3: return
	side(fx, "hands", 0, mid(w), w.face, size(w) * (.75 + .3 * full(w)) * seg(k, .3, 1), 1, 4, [0, 1, 2, 3, 2, 1][int(w.t / .16) % 6])

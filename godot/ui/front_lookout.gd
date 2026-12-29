extends FrontWitch
## The Galecrag's lookout (v0.150, docs/vista-de-frente.md): from the watchman's post you see the four zones round Hollowmere at once, as they
## are in your game: the lava running or cold, the lighthouse in your colour, whose roofs are gone. You look to the sides, and with Osk's
## spyglass from close. Nothing is ever pointed at: along the stone road there are hollows, one side and then the other, and hardly ever, in a
## cloud, there is the shape of something with towers. Neither says a word. Stand-in art (tools/front/lookout.py).

const WIDE := 3800.0
const START := 690.0
const PAN := 620.0          # how fast you turn your head, in units a second
const EDGE := 210.0         # how near the edge the mouse has to be
const NEAR := 1.2           # what is right under the post slides by faster
const FAR := .8
const SKY := .35
const ZOOM := 3.0
const MID := Vector2(960, 560)
const RAISE := .3
const RESTS := .9           # looking at one thing this long
const ISLE_ONE_IN := 12     # visits
const ISLE_AFTER := 9.0
const ISLE_FOR := 46.0
const STRIP := 9.0
const FLASH := 24.0         # the smugglers' three flashes

## Where each thing is, and how near the glass has to be to it.
const SPOTS := {"farm": [2010, 790, 46], "camp": [2200, 688, 34], "vega": [2150, 724, 30], "light": [3392, 738, 40], "halla": [3112, 736, 30], "stilts": [2905, 862, 62],
	"reeds": [3090, 842, 60], "hub": [1650, 854, 96], "quarry": [640, 764, 190], "lava": [2400, 716, 80], "volcano": [2390, 570, 110], "rime": [3690, 780, 130]}
const HUB_LIT := [[1588, 846], [1612, 858], [1640, 842], [1662, 862], [1700, 850], [1728, 860]]
const HOMES := [1, 2, 4, 5, 0, 7, 6, 3]    # back to front
const SMOKES := [[1602, 838, .5, "#e8dcd4"], [1660, 830, .55, "#e8dcd4"], [1716, 844, .5, "#e8dcd4"]]

static var force_isle := false     # (tests)
static var _where := {}

var left := START
var aim := MID                      # what the glass is on, over the picture as you see it without
var up := false
var _k := 0.0
var _soft: Texture2D
var _isle := false
var _rest := 0.0
var _on := ""
var _said := ""
var _said_t := 0.0
var _by_mouse := Vector2.INF
var _over: Node2D            # what the night doesn't darken: lit windows, fire, stars and what is written


func build() -> void:
	what = "lookout"
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if _where.is_empty(): _where = JSON.parse_string(FileAccess.get_file_as_string("res://assets/front/lookout.json"))
	_soft = Skies.soft()
	_over = Node2D.new()
	_over.draw.connect(_shines)
	add_child(_over)
	_isle = force_isle or randi() % ISLE_ONE_IN == 0
	if not GaleSecrets._of("looked", false):
		GaleSecrets._d().looked = true
		_tell(LookoutWords.FIRST)
		Save.save()


func lit() -> bool: return true
func hints() -> Array: return [["interact", LookoutWords.P_LOWER if up else LookoutWords.P_GLASS]] if Artifacts.has("spy") else []
func press() -> bool:
	if not Artifacts.has("spy"): return false
	up = not up
	_rest = 0.0
	_said = ""
	Sound.play("page", null, -6, 1.5)
	return true
func back() -> bool:
	if up: press()
	else: return false
	return true


func _tell(s: String) -> void:
	_said = s
	_said_t = 0.0


func update(dt: float) -> void:
	self_modulate = Daytime.sky().lightened(.12)      # (the hour it is; from up here a little more is seen)
	_over.queue_redraw()
	_k = move_toward(_k, 1.0 if up else 0.0, dt / RAISE)
	_said_t += dt
	var v := Controls.move_vector()
	if v.length() < .3: v = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if v.length() < .3 and Controls.device == Controls.Device.PAD: v = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	var m := view.pointer()
	if _by_mouse == Vector2.INF: _by_mouse = view._mouse
	var mouse := Controls.device != Controls.Device.PAD and view._mouse.distance_to(_by_mouse) > 4
	if up:
		if v != Vector2.ZERO:
			aim += v * PAN * .85 * dt
			_by_mouse = view._mouse
		elif mouse: aim = aim.lerp(m, 1 - exp(-7 * dt))
		var over := aim.x - clampf(aim.x, 260, 1660)
		if over != 0:
			var to := clampf(left + over * minf(1, 4 * dt), 0, WIDE - SIZE.x)
			aim.x -= to - left
			left = to
		aim = aim.clamp(Vector2(60, 300), Vector2(1860, 1090))
	else:
		var way := v.x
		if v == Vector2.ZERO and mouse: way = -clampf((EDGE - m.x) / EDGE, 0, 1) + clampf((m.x - SIZE.x + EDGE) / EDGE, 0, 1)
		left = clampf(left + way * PAN * dt, 0, WIDE - SIZE.x)
		aim = aim.lerp(MID, 1 - exp(-6 * dt))
	_look(dt)
	queue_redraw()


## Resting the glass on something you know says what you see. Of what is odd, nothing.
func _look(dt: float) -> void:
	var now := _under() if _k >= 1 else ""
	if now != _on:
		_on = now
		_rest = 0.0
	if now == "" or _rest < 0: return
	_rest += dt
	if _rest < RESTS: return
	_rest = -1.0
	var s := words(now)
	if s != "": _tell(s)


func _under() -> String:
	var p := aim + Vector2(left, 0)
	var q := aim + Vector2(left * NEAR, 0)
	if q.y > 900 and q.x > 1010 and q.x < 1900: return "calma"
	var best := ""
	var least := 1.0
	for id in SPOTS:
		var d := p.distance_to(Vector2(SPOTS[id][0], SPOTS[id][1])) / float(SPOTS[id][2])
		if d < least and (id != "reeds" or ReedNight.burnt("marsh")):
			least = d
			best = id
	return best


static func words(id: String) -> String:
	var W := LookoutWords
	match id:
		"quarry": return W.QUARRY_WORKS if Colossus.works() else W.QUARRY
		"hub": return W.HUB_MORE if Skies.moved() else W.HUB
		"farm": return W.FARM_GONE if Spill.lost("farm") else W.FARM
		"camp": return W.CAMP_GONE if Spill.lost("camp") else W.CAMP
		"vega": return W.VEGA
		"lava": return W.LAVA_COLD if Porter.cold() else W.LAVA
		"volcano": return W.VOLCANO
		"light": return W.LIGHT if Beacon.lit() else W.LIGHT_OUT
		"stilts": return W.STILTS_LESS if _sunk() > 0 else W.STILTS
		"reeds": return W.REEDS
		"rime": return W.RIME_UP if Props.all_up() else W.RIME_ALIVE if Drop.state() == "done" else W.RIME
		"halla":
			if Witch.burnt(): return W.HALLA_BURNT
			if not Witch.gone("marsh"): return W.HALLA
			return W.HALLA_FRIEND if _halla() else W.HALLA_DARK
		"calma": return {"ready": W.CALMA_READY, "late": W.CALMA_LATE, "sold": W.CALMA_STILL}.get(Skies.how(), W.CALMA)
	return ""


static func _halla() -> bool: return not Witch.burnt() and (not Witch.gone("marsh") or Surge.halla() not in ["dead", "lost"])
## How many of the village's houses are gone: under the water, or on the hermit's back.
static func _sunk() -> int: return mini(6, Surge.houses() + (1 if Hermit.worn() == "house" else 0))
static func _raining(zone_id: String) -> float:
	if not Skies.flown(): return 0.0
	var s := fposmod(float(Save.d.played) - SkiesData.ZONES[zone_id], SkiesData.ROUND)
	return smoothstep(0, 6, s) * smoothstep(0, 6, SkiesData.RAINS - s) if s < SkiesData.RAINS else 0.0


# ---------------------------------------------------------------- drawing

func _tf(f: float) -> void:
	var z := lerpf(1, ZOOM, smoothstep(0, 1, _k))
	var c := aim.lerp(MID, smoothstep(0, 1, _k))
	draw_set_transform(c + (Vector2(-left * f, 0) - aim) * z, 0, Vector2.ONE * z)


func _put(n: String, at := Vector2.INF, c := Color.WHITE, k := 1.0) -> void:
	var a: Array = _where[n]
	draw_texture_rect(tex("lookout-" + n), Rect2(Vector2(a[0], a[1]) if at == Vector2.INF else at, Vector2(a[2], a[3]) * k), false, c)


func _glow(p: Vector2, r: Vector2, c: Color) -> void: draw_texture_rect(_soft, Rect2(p - r, r * 2), false, c)


## How the wind blows what goes up: gusts while she is tied, a steady east once she has flown, and nothing when there is none.
func _wind() -> float:
	if Skies.still(): return 0.0
	return .8 if Skies.flown() else .35 + .65 * maxf(0, sin(t * .52))


func _smoke(p: Vector2, big: float, c: Color, n := 11) -> void:
	var lean := _wind()
	for i in n:
		var f := fposmod(t * .07 + float(i) / n, 1.0)
		var q := p + Vector2((lean * 62 * f * f + sin(i * 2.1 + t * .4) * 5 * f) * big, -64 * f * big * (1.25 - .45 * lean))
		_glow(q, Vector2(1.3, 1) * (4 + 20 * f) * big, Color(c, .5 * (1 - f) * minf(1, f * 9)))


func _draw() -> void:
	if view == null: return
	_tf(0)
	_put("sky")
	_sky()
	_tf(FAR)
	_put("far")
	_tf(1)
	_put("land-0")
	_put("land-1")
	_valley()
	_marsh()
	for q in SMOKES: _smoke(Vector2(q[0], q[1]), q[2], Color(q[3]))
	if Skies.moved(): for q in [[1580, 850], [1690, 834], [1740, 852]]: _smoke(Vector2(q[0], q[1]), .5, Color("#e8dcd4"))
	for q in [[3606, 756], [3622, 753]] if Props.all_up() else [[3592, 796], [3614, 799]]: _smoke(Vector2(q[0], q[1]), .4, Color("#8d95a8"))
	if Colossus.works(): _works()
	_rain(Vector2(1650, 860), 420, _raining("hub"))
	_rain(Vector2(2280, 740), 400, _raining("cinder"))
	_tf(NEAR)
	_near()
	draw_set_transform(Vector2.ZERO)
	var bare := 1 - smoothstep(0, .7, _k)
	if bare > 0: _put("near", Vector2.INF, Color(1, 1, 1, bare))
	if _k > 0: _lens()


## What shines at night, over the picture once the hour has darkened it: who is awake is seen from here.
func _shines() -> void:
	if view == null: return
	var g := Daytime.glow()
	if g > 0:
		if Daytime.night(): for i in 70: _light(Vector2(fposmod(i * 397.0, 2600) - 60, 96 + fposmod(i * 83.0, 300)), SKY * .3, 2.4 + i % 3, Color("#eef0ff", (.35 + .3 * sin(t * .9 + i * 2.3)) * g))
		var warm := Color("#ffc46a", .85 * g)
		for q in HUB_LIT: _light(Vector2(q[0], q[1]), 1, 6, warm)
		if not Spill.lost("farm"): _light(Vector2(2010, 792), 1, 7, warm)
		if not Spill.lost("camp"): _light(Vector2(2200, 692), 1, 7, warm)
		_light(Vector2(2161, 722), 1, 4, warm)
		if _halla(): _light(Vector2(3119, 737), 1, 7, warm)
		for i in 8: if i >= _sunk() and i % 3 != 1:
			var a: Array = _where["stilt-%d" % i]
			_light(Vector2(a[0] + 14, a[1] + 15), 1, 6, warm)
		if Beacon.lit(): _light(Vector2(3392, 720), 1, 34, Color(Color(MagicData.ELEMENTS[Beacon.el()].c).lightened(.25), g))
		if Colossus.works(): for i in 3: _light(Vector2(478 + i * 29, 818), 1, 6, warm)
		if not Porter.cold():
			for q in [[2340, 674, 60], [2310, 700, 64], [2400, 720, 80], [2510, 746, 100]]: _light(Vector2(q[0], q[1]), 1, q[2] * .8, Color("#ff6a20", .4 * g))
			_light(Vector2(2394, 510), 1, 60, Color("#ff8a3c", .5 * g))
		var torn := Storm.roofs()
		for i in HOMES: if not (torn.has(i) or torn.has(float(i))) and (Skies.how() != "late" or i in [0, 3]) and (i % 3 != 2 or not Daytime.night()):
			var a: Array = _where["calma-%d" % i]
			_light(Vector2(a[0] + 74, a[1] + 62), NEAR, 20, warm)
	if _said != "" and _said_t < STRIP:
		# (over the sky; with the glass up, under it)
		_over.draw_set_transform(Vector2(0, 110 if up else -700))
		_strip(T(_said), _over)
		_over.draw_set_transform(Vector2.ZERO)


func _light(p: Vector2, f: float, r: float, c: Color) -> void:
	var k := smoothstep(0, 1, _k)
	var z := lerpf(1, ZOOM, k)
	var q := aim.lerp(MID, k) + (p + Vector2(-left * f, 0) - aim) * z
	if _k > 0 and q.distance_to(MID) > lerpf(1500, 500, k) - 10: return      # (outside the glass)
	for s in [[2.2, .45], [1.0, 1.0]]: _over.draw_texture_rect(_soft, Rect2(q - Vector2.ONE * r * s[0] * z, Vector2.ONE * r * 2 * s[0] * z), false, Color(c, c.a * s[1]))


func _sky() -> void:
	var go := 0.0 if Skies.still() else 9.0
	for i in 7:
		var n := "cloud-%d" % (i % 3)
		var f := SKY * (1.0 + .1 * (i % 3))
		_tf(f)
		var x := fposmod(i * 540.0 + t * go * (1 + .2 * (i % 3)), 3700.0) - 1000
		_put(n, Vector2(x, 70 + 118 * (i % 4) + 23 * (i % 3)), Color(1, 1, 1, .85))
	if _isle: _shape()


## Hardly ever: in a big cloud, that goes by on its own way, something with towers.
func _shape() -> void:
	var s := t - ISLE_AFTER
	if s < 0 or s > ISLE_FOR and not force_isle: return
	_tf(SKY)
	var a := smoothstep(0, 8, s) * (1.0 if force_isle else smoothstep(0, 9, ISLE_FOR - s))
	var p := Vector2(660 + s * 7, 176 + 5 * sin(s * .3))
	_put("cloud-2", p + Vector2(-170, 90), Color(1, 1, 1, a), .8)
	# (the cloud opens over it now and then)
	_put("isle", p, Color(.94, .82, .96, a * (.13 + .2 * smoothstep(-.2, .9, sin(s * .42)))), .82)
	_put("cloud-0", p + Vector2(-190 + 6 * sin(s * .2), 40), Color(1, 1, 1, a), .95)
	_put("cloud-1", p + Vector2(-60, 116), Color(1, 1, 1, a), 1.0)
	if _k >= 1 and aim.distance_to(p + Vector2(210 - left * SKY, 110)) < 190 and not GaleSecrets._of("isle", false):
		GaleSecrets._d().isle = true
		Save.save()


func _valley() -> void:
	var cold := Porter.cold()
	_smoke(Vector2(2394, 508), 2.6, Color("#5a4650") if not cold else Color("#a89aa4"), 16)
	if not cold:
		_glow(Vector2(2394, 510), Vector2(64, 34), Color("#ff8a3c", .34 + .06 * sin(t * 1.7)))
		for q in [[2340, 674, 60], [2310, 700, 64], [2400, 720, 80], [2510, 746, 100]]: _glow(Vector2(q[0], q[1]), Vector2(q[2], q[2] * .4), Color("#ff7a30", .3 + .07 * sin(t * 1.3 + q[0])))
	_put("lava-cold" if cold else "lava", Vector2.INF, Color.WHITE if cold else Color.WHITE.darkened(.05 + .05 * sin(t * 1.1)))
	if Skies.flown(): _put("green", Vector2.INF, Color(1, 1, 1, .9))
	var gone := Spill.lost("farm")
	_put("farm-gone" if gone else "farm")
	if not gone: _smoke(Vector2(2000, 778), .45, Color("#e8dcd4"))
	_put("tents-gone" if Spill.lost("camp") else "tents")
	_smoke(Vector2(2161, 715), .5, Color("#d8ccd0"))


func _marsh() -> void:
	_put("lighthouse")
	if ReedNight.burnt("marsh"): _put("reeds-burnt")
	_put("halla-burnt" if Witch.burnt() else "halla", Vector2.INF, Color.WHITE)
	if _halla():
		_glow(Vector2(3119, 737), Vector2(9, 7), Color("#ffd68a", .75))
		_smoke(Vector2(3108, 726), .4, Color("#dfe8f2"))
	var sunk := _sunk()
	for i in 8: if i >= sunk:
		_put("stilt-%d" % i)
		var a: Array = _where["stilt-%d" % i]
		_glow(Vector2(a[0] + 26, a[1] + 34 + 2 * sin(t * 2 + i)), Vector2(7, 9), Color("#ffd68a", .3))
	var lamp := Vector2(3392, 720)
	if not Beacon.lit():
		# (three flashes, for a barge)
		var s := fposmod(t, FLASH) - 5
		if Beacon.held() and s > 0 and s < 2.4 and fposmod(s, .8) < .34: _glow(lamp, Vector2(60, 46), Color("#fff2c8", .95))
		return
	_put("ship", Vector2(3190 - 60 * smoothstep(0, 1, fposmod(t / 90, 1)), 690 + 8 * smoothstep(0, 1, fposmod(t / 90, 1))))
	var c := Color(MagicData.ELEMENTS[Beacon.el()].c).lightened(.25)
	for side in 2:
		var turn := t * .55 + side * PI
		var u := cos(turn)
		var far := Vector2(u * 640, -14 - 26 * sin(turn))
		var half := 6 + 40 * (.4 + .6 * (1 - sin(turn)) / 2)
		var a := .34 * (.35 + .65 * (1 - sin(turn)) / 2)
		draw_polygon(PackedVector2Array([lamp, lamp + far + Vector2(0, -half), lamp + far + Vector2(0, half)]), PackedColorArray([Color(c, a), Color(c, 0), Color(c, 0)]))
	var now := .7 + .3 * absf(sin(t * .55))
	_glow(lamp, Vector2(70, 54) * now, Color(c, .8))
	_glow(lamp, Vector2(14, 12), Color(1, 1, 1, .95))


func _works() -> void:
	for q in [[600, 776], [742, 768], [690, 790]]: _smoke(Vector2(q[0], q[1]), .45, Color("#dccfb8"), 7)
	# the cart on the rails, up and down
	var f := absf(fposmod(t / 26, 2.0) - 1)
	var p := Vector2(735, 786).lerp(Vector2(868, 756), smoothstep(.08, .92, f))
	draw_rect(Rect2(p - Vector2(3.4, 4), Vector2(6.8, 3)), Color("#6a4a3a"))
	draw_rect(Rect2(p - Vector2(2.6, 5.2), Vector2(5.2, 1.6)), Color("#ddd0b8"))
	for i in 3: _glow(Vector2(478 + i * 29, 818), Vector2(6, 5), Color("#ffd68a", .8))


## A shower, seen whole: a grey curtain under its cloud.
func _rain(p: Vector2, wide: float, a: float) -> void:
	if a <= 0: return
	var lean := 26.0
	for q in [[-.75, -400, .9, 2], [-.35, -430, .85, 0], [-.7, -372, 1.0, 1], [-.1, -380, 1.0, 1]]: _put("cloud-%d" % q[3], p + Vector2(wide * q[0], q[1]), Color(.46, .48, .62, .95 * a), wide / 620 * q[2])
	var n := 34
	for i in n:
		var x := (float(i) / (n - 1) - .5) * wide
		var k := a * cos(x / wide * PI) * (.13 + .05 * sin(i * 1.3 + t * .8))
		var w := wide / n * 4.0
		var q := p + Vector2(x, 0)
		draw_polygon(PackedVector2Array([q + Vector2(lean + 30, -320), q + Vector2(lean + 30 + w, -320), q + Vector2(w, 12), q + Vector2(0, 12)]), PackedColorArray([Color("#7f88a8", k), Color("#7f88a8", k), Color("#c4cbe0", k * .3), Color("#c4cbe0", k * .3)]))


func _near() -> void:
	_put("slopes")
	_put("crags")
	var how := Skies.how()
	var torn := Storm.roofs()
	_put("bridges")
	for i in HOMES:
		var is_torn := torn.has(i) or torn.has(float(i))
		_put("calma-%d%s" % [i, "-torn" if is_torn else ""])
		if not is_torn and (how != "late" or i in [0, 3]):
			var a: Array = _where["calma-%d" % i]
			_glow(Vector2(a[0] + 74, a[1] + 58), Vector2(24, 18), Color("#ffd68a", .3))
			if i % 2 == 0: _smoke(Vector2(a[0] + 56, a[1] + 26), .8, Color("#efe4dc"), 9)
	# the cloud, that hangs from the mountain under all this
	var veil := Skies.veil()
	if veil > 0:
		var low := Skies.lower() * 46
		var thick := .62 * veil * minf(1.5, Skies.thicker())
		for i in 26:
			var x := fposmod(i * 197.0 + t * 5 * _wind(), 4500.0) - 150
			_glow(Vector2(x, 1150 + low + 24 * sin(i * 1.9) + 5 * sin(t * .3 + i)), Vector2(270, 76), Color("#eadfe6", thick))
			_glow(Vector2(x + 90, 1192 + low + 10 * sin(i * 2.9)), Vector2(230, 70), Color("#fbf1ee", thick))
	_shower(_raining("crag"))


func _shower(a: float) -> void:
	if a <= 0: return
	for i in 150:
		var p := Vector2(left * NEAR + fposmod(i * 331.0 + t * 190, 2000.0) - 40, fposmod(i * 173.0 + t * (1100 + 7 * i), 1260.0) - 40)
		draw_line(p, p + Vector2(7, 44), Color(.85, .9, 1, .3 * a), 1.6, true)


func _lens() -> void:
	var r := lerpf(1500, 500, smoothstep(0, 1, _k))
	var ring := PackedVector2Array()
	for i in 97: ring.append(MID + Vector2.from_angle(TAU * i / 96) * r)
	# all round it, dark
	for i in 96:
		var a := MID + (ring[i] - MID).normalized() * 2300
		var b := MID + (ring[i + 1] - MID).normalized() * 2300
		draw_colored_polygon(PackedVector2Array([ring[i], ring[i + 1], b, a]), Color("#0b0909"))
	for i in 96:
		var u := (ring[i] - MID) * .76
		var v := (ring[i + 1] - MID) * .76
		var c := Color(.03, .05, .09, .78)
		draw_polygon(PackedVector2Array([ring[i], ring[i + 1], MID + v, MID + u]), PackedColorArray([c, c, Color(c, 0), Color(c, 0)]))
	draw_arc(MID, r + 9, 0, TAU, 128, Color("#6d4f28"), 20, true)
	draw_arc(MID, r + 13, 2.6, 4.9, 64, Color("#c79a52"), 5, true)
	draw_arc(MID, r + 1, 0, TAU, 128, Color("#1a120c"), 4, true)

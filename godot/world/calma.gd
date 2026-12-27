class_name Calma
extends Node2D
## La Calma (v0.144, docs/zona-stormcrag-misiones.md §3): eight houses over the cloud, and those who live in them. They have soup, a net to
## sleep in and something to say; only one thing makes them go quiet. Who says what is in KiteWords, where things are in KiteData.
## Save.d.calma: ate, when you had your last bowl; asked, whom you have asked about what is above.

static var w := {}
static var _full = null

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * KiteData.T
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func _d() -> Dictionary:
	var d = Save.d.get("calma")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.calma = {}
	Save.d.calma.merge({"ate": -1e9, "asked": [], "been": false, "turn": {}})
	_full = Save.d.calma
	return _full


static func been() -> bool: return Save.d.get("calma") is Dictionary and _d().been


static func lay(zone: Zone) -> void:
	w = {}
	if zone.id != KiteData.ZONE or not Peaks.on(): return
	w = {"zone": zone, "say": "", "say_t": 0.0, "said": {}, "steam": 0.0}
	Deep._disc(zone, sq(KiteData.POT), 17, Storeys.walk(0))
	for i in 3: Deep._disc(zone, sq(KiteData.WALL) + Vector2((i - 1) * 44, 0), 20, Storeys.walk(0))
	var v := Calma.new()
	v.name = "Calma"
	v.z_as_relative = false
	v.z_index = 1
	zone.add_child(v)
	var words := Node2D.new()
	words.z_as_relative = false
	words.z_index = 8
	words.visibility_layer = GameWorld.LABELS
	words.draw.connect(v._draw_words.bind(words))
	v.add_child(words)
	v.set_meta("words", words)


static func near(p: Vector2) -> String:
	if Storm.busy(): return ""
	if not on() or Run.fight > 0 or Grip.busy(): return ""
	if p.distance_to(sq(KiteData.POT)) < KiteData.NEAR: return "calma:soup"
	if p.distance_to(sq(KiteData.WALL)) < KiteData.NEAR + 34: return "calma:wall"
	if p.distance_to(sq(KiteData.BASKETS)) < KiteData.NEAR + 26: return "calma:baskets"
	for i in KiteData.NETS.size(): if not Prep.hoisted(i) and p.distance_to(sq(KiteData.NETS[i])) < KiteData.NEAR: return "calma:net"
	return ""


static func use(what: String) -> void:
	match what.get_slice(":", 1):
		"soup":
			if Save.d.played - float(_d().ate) < KarmaData.DAY: return _say(T(KiteWords.FULL))
			_d().ate = Save.d.played
			Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + KiteData.BOWL)
			Run.P.hp = Run.P.max
			Run.toast(T(KiteWords.SOUP).format({"m": roundi(Save.d.rested / 60)}), Color("#ffe9a8"))
			Sound.play("ui_click", Run.P.position, -2, .7)
			Save.save()
		"wall": Run.front_now = "names"
		"baskets":
			Nest._d().seen = true
			_say(T(NestWords.BASKETS_COLD if Nest.told() else KiteWords.BASKETS))
		"net":
			if not w.said.has("net"):      # (the first time, what they are)
				w.said.net = true
				return _say(T(KiteWords.NETS))
			Run.P.hp = Run.P.max
			Run.P.mana = Run.P.max_mana
			Artifacts.rest()
			Run.fade = 1.8
			Run.toast(T(KiteWords.SLEPT), Color("#cfe9ff"))
			Save.save()


static func prompt(what: String) -> String:
	match what.get_slice(":", 1):
		"soup": return KiteWords.P_SOUP
		"net": return KiteWords.P_REST if w.said.has("net") else KiteWords.P_LOOK
	return KiteWords.P_LOOK


static func _say(s: String) -> void:
	w.say = s
	w.say_t = 0.0


# ---------------------------------------------------------------- who says what

static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := KiteWords
	var bye := [{"label": T(W.BYE), "fn": close}]
	if id == "odo" and on() and Kite.home("odo") != null: return Quests._say(n, T(W.O_UP), bye)
	if not W.FOLK.has(id): return {}
	if id == "wren":
		if Run.zone != null and Run.zone.id != KiteData.ZONE: return Quests._say(n, _turn(id, W.W_DOWN), bye)
		if not Kite.done(): return Kite.talk(n, close, reopen)
	var f: Dictionary = W.FOLK[id]
	var text: String = T(W.BEFORE[id]) if not Kite.done() and W.BEFORE.has(id) else ""
	if text == "":
		var news := Rumours.line_from(id)
		text = T(SkiesWords.FEAST[id]) if Skies.feasting() and SkiesWords.FEAST.has(id) else T(news) if news != "" else _turn(id + Storm.state(), Skies.says(id, Storm.says(id) + Nest.says(id) + (f.say if Nest.chain() != "sold" else []))) if Storm.state() != "done" else _turn(id + ("left" if Skies.moved() else "done"), Skies.says(id, Storm.says(id)))
	var next := func(s: String): Run.dialog_next = Quests._say(n, T(s), bye)
	var out := []
	out.append_array(Nest.asks(id, n, close, reopen))
	out.append_array(Sled.asks(id, n, close, reopen))
	out.append_array(GaleSecrets.asks(id, n, close, reopen))
	for q in f.ask: if id != "hesper" or not Nest._of("story", false) and not Nest.told(): out.append({"label": T(q[0]), "fn": func():
		if id == "hesper": Nest._d().hint = true
		next.call(q[1])
		reopen.call()})
	if Storm.state() != "done" and (id != "hesper" or not Nest._of("story", false) and not Nest.told()): out.append({"label": T(W.Q_UP), "fn": func():
		if not _d().asked.has(id): _d().asked.append(id)
		next.call(f.up)
		reopen.call()})
	return Quests._say(n, text, out + bye)


## One thing after another, beginning with the first.
static func _turn(id: String, list: Array) -> String:
	var k: int = int(_d().get("turn", {}).get(id, 0))
	_d().turn[id] = k + 1
	return T(list[k % list.size()])


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(dt: float) -> void:
	if not on() or not is_same(w.zone, get_parent()): return
	w.steam += dt
	if not _d().been and Run.P != null and Run.P.position.distance_to(sq(KiteData.POT)) < 12 * KiteData.T: _d().been = true
	if w.say != "":
		w.say_t += dt
		if w.say_t > 9 or w.say_t > 2.5 and Run.P.move != Vector2.ZERO: w.say = ""
	queue_redraw()
	(get_meta("words") as Node2D).queue_redraw()


static func _sees(p: Vector2) -> bool: return Run.P.position.distance_to(p) < 1300


func _draw() -> void:
	if not on() or get_parent() != Run.zone or Run.P == null or w.zone != get_parent(): return
	for i in KiteData.NETS.size():
		var q: Array = KiteData.NETS[i]
		if not Prep.hoisted(i) and _sees(sq(q)): _net(sq(q), deg_to_rad(q[2]))
	if _sees(sq(KiteData.POT)): _pot(sq(KiteData.POT))
	if _sees(sq(KiteData.WALL)): _wall(sq(KiteData.WALL))
	if _sees(sq(KiteData.BASKETS)): _baskets(sq(KiteData.BASKETS))


## A windbreak net, down between two posts, with a cushion in it.
func _net(p: Vector2, a: float) -> void:
	draw_set_transform(p + Vector2(6, 9), a)
	draw_colored_polygon(_sag(50, 21), Color(0, 0, 0, .22))
	draw_set_transform(p, a)
	draw_colored_polygon(_sag(50, 21), Color(.30, .24, .16, .35))
	for i in range(-5, 6):
		var x := i * 9.0
		var h := 21.0 * (1 - .42 * pow(1 - absf(x) / 50, 2)) if absf(x) < 50 else 0.0
		for c in [[Color("#33281a"), 4.0], [Color("#c2a670"), 2.2]]:
			draw_line(Vector2(x - 5, -h), Vector2(x + 5, h), c[0], c[1], true)
			draw_line(Vector2(x + 5, -h), Vector2(x - 5, h), c[0], c[1], true)
	for s in [-1, 1]:
		var edge := PackedVector2Array()
		for i in 21:
			var x := -50 + i * 5.0
			edge.append(Vector2(x, s * 21.0 * (1 - .42 * pow(1 - absf(x) / 50, 2))))
		draw_polyline(edge, Color("#33281a"), 6, true)
		draw_polyline(edge, Color("#b59a68"), 3.6, true)
		draw_line(Vector2(s * 50, -21), Vector2(s * 66, 0), Color("#33281a"), 5, true)
		draw_line(Vector2(s * 50, 21), Vector2(s * 66, 0), Color("#33281a"), 5, true)
		draw_line(Vector2(s * 50, -21), Vector2(s * 66, 0), Color("#b59a68"), 2.8, true)
		draw_line(Vector2(s * 50, 21), Vector2(s * 66, 0), Color("#b59a68"), 2.8, true)
		for c in [[8.5, "#33281a"], [7.0, "#7d5c38"], [3.6, "#a07c50"]]: draw_circle(Vector2(s * 68, 0), c[0], Color(c[1]), true, -1, true)
		draw_arc(Vector2(s * 51, -20), 4.5, 0, TAU, 14, Color("#8f5a3a"), 2.4, true)
		draw_arc(Vector2(s * 51, 20), 4.5, 0, TAU, 14, Color("#8f5a3a"), 2.4, true)
	var cushion := StyleBoxFlat.new()
	cushion.bg_color = Color(PeaksData.FLAGS[int(absf(p.x)) % 4]).lightened(.12)
	cushion.border_color = Color("#2a2018")
	cushion.set_border_width_all(2)
	cushion.set_corner_radius_all(5)
	draw_style_box(cushion, Rect2(22, -9, 15, 18))
	draw_set_transform(Vector2.ZERO)


static func _sag(half: float, h: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for s in [-1, 1]:
		for i in 11:
			var x: float = (-half + i * half / 5.0) * -s
			out.append(Vector2(x, s * h * (1 - .42 * pow(1 - absf(x) / half, 2))))
	return out


## A pot over its fire, and bowls on a flat stone.
func _pot(p: Vector2) -> void:
	draw_circle(p + Vector2(5, 7), 23, Color(0, 0, 0, .28), true, -1, true)
	for i in 9:
		var q := p + Vector2.from_angle(TAU * i / 9 + .2) * 21
		draw_circle(q, 6.4, Color("#2f2c28"), true, -1, true)
		draw_circle(q, 5.0, Color("#8e897e") if i % 2 else Color("#a19c90"), true, -1, true)
	var glow := .75 + .25 * sin(w.steam * 7)
	draw_circle(p, 16.5, Color(1, .52, .16, .85 * glow), true, -1, true)
	draw_circle(p, 14.6, Color("#1c1a1a"), true, -1, true)
	draw_circle(p, 12.8, Color("#4a4a50"), true, -1, true)
	draw_circle(p, 10.8, Color("#1c1a1a"), true, -1, true)
	draw_circle(p, 9.8, Color("#b0763a"), true, -1, true)
	for i in 5:
		var q := p + Vector2.from_angle(i * 1.9 + w.steam * .15) * (3 + i)
		draw_circle(q, 1.7, Color("#e0b060") if i % 2 else Color("#7f9a4a"), true, -1, true)
	draw_line(p + Vector2(4, -3), p + Vector2(18, -16), Color("#2a1d12"), 4.4, true)
	draw_line(p + Vector2(4, -3), p + Vector2(18, -16), Color("#9a7548"), 2.6, true)
	_steam(p)


func _steam(p: Vector2) -> void:
	if Peaks._soft == null: return
	for i in 4:
		var k := fmod(w.steam * .33 + i * .25, 1.0)
		var r := 8 + 16 * k
		draw_texture_rect(Peaks._soft, Rect2(p + Vector2(10 * k + 4 * sin(w.steam + i * 2), -26 * k) - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, .5 * sin(PI * k)))


## A long upright slab, seen from above: its top edge, and the worn grass before it.
func _wall(p: Vector2) -> void:
	draw_rect(Rect2(p + Vector2(-64, -4), Vector2(134, 24)), Color(0, 0, 0, .26))
	draw_rect(Rect2(p - Vector2(66, 12), Vector2(132, 24)), Color("#2c2a28"))
	draw_rect(Rect2(p - Vector2(64, 10), Vector2(128, 20)), Color("#8d897f"))
	draw_rect(Rect2(p - Vector2(64, 10), Vector2(128, 8)), Color("#a5a196"))
	for x in [-31, 4, 33]: draw_line(p + Vector2(x, -10), p + Vector2(x + 2, 10), Color("#4a4742"), 1.6, true)


## Forty years of baskets, in rows; the last one steams.
func _baskets(p: Vector2) -> void:
	for i in 23:
		var row := i / 8
		var q := p + Vector2((i % 8) * 15.5 - 54 + (row % 2) * 6, row * 15.0 - 15) + Vector2(sin(i * 7.0), cos(i * 5.0)) * 1.6
		var old := 1 - i / 22.0
		draw_circle(q + Vector2(2, 3), 7.4, Color(0, 0, 0, .25), true, -1, true)
		draw_circle(q, 7.4, Color("#2a2018"), true, -1, true)
		draw_circle(q, 6.2, Color("#b08a52").lerp(Color("#8d8a84"), old), true, -1, true)
		draw_circle(q, 4.6, Color("#c8503c").lerp(Color("#a7a49d"), minf(1, old * 1.5)) if i % 2 else Color("#e6dcc4").lerp(Color("#9b9890"), old), true, -1, true)
		draw_arc(q, 6.2, -.5, PI + .5, 12, Color("#6d5230").lerp(Color("#6a6862"), old), 1.6, true)
		if i == 22: _steam(q)


func _draw_words(ci: Node2D) -> void:
	if not on() or Run.quiet or Run.P == null: return
	if w.say != "": TroubleLayer.bubble_on(ci, Run.P.position + Vector2(0, -40), w.say, minf(1, w.say_t * 5))
	elif Run.talk_to.begins_with("calma:"): Look.wtext(ci, Look.BODY, 14, T(prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))
